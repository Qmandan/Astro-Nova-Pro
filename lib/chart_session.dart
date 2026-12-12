import 'package:shared_preferences/shared_preferences.dart';
import 'chart_layers.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
import 'ephemeris.dart';
import 'hamburg.dart';
import 'midpoints.dart';
import 'predictive.dart';
import 'uranian_factor.dart';
import 'uranian_formula_store.dart';
import 'uranian_layer_catalog.dart';

typedef Kind = ChartLayerKind;
const methods = {
  Kind.natal: 'Natal',
  Kind.transit: 'Transit',
  Kind.secondaryProgression: 'Sekonder progresyon',
  Kind.solarArc: 'Solar arc',
  Kind.solarReturn: 'Solar return',
  Kind.lunarReturn: 'Lunar return',
};
const uranianIds = {
  Kind.natal: UranianLayer.natal,
  Kind.transit: UranianLayer.transit,
  Kind.secondaryProgression: UranianLayer.progressed,
  Kind.solarArc: UranianLayer.solarArc,
  Kind.relationship: UranianLayer.secondaryNatal,
};

enum StepUnit { dakika, saat, gun, ay, yil }

DateTime advanceUtc(DateTime t, StepUnit unit, int n) {
  if (!t.isUtc) throw ArgumentError('UTC gerekli');
  if (unit.index < 3)
    return t.add(Duration(minutes: n * [1, 60, 1440][unit.index]));
  final month = t.month + n * (unit == StepUnit.ay ? 1 : 12);
  final last = DateTime.utc(t.year, month + 1, 0).day;
  return DateTime.utc(
    t.year,
    month,
    t.day > last ? last : t.day,
    t.hour,
    t.minute,
    t.second,
    t.millisecond,
    t.microsecond,
  );
}

class ChartRequest {
  final ChartLayer natal;
  final ChartLayer? partner;
  final double lat, lon;
  final String system, profile;
  final Map<int, double> orbs;
  ChartRequest(
    ChartData chart,
    DateTime birth,
    this.lat,
    this.lon,
    this.system,
    this.profile,
    Map<int, double> orbs, {
    this.partner,
  }) : natal = ChartLayer.fromChart(
         id: Kind.natal.name,
         label: 'Natal',
         kind: Kind.natal,
         utc: birth,
         chart: chart,
       ),
       orbs = Map.unmodifiable(orbs);
  ChartLayer resolve(Kind k, DateTime target) {
    if (k == Kind.natal) return natal;
    if (k == partner?.kind) return partner!;
    final engine = Predictive(
      Ephemeris(),
      lat,
      lon,
      system,
      settings: natal.settings,
    );
    final birth = natal.utc;
    var epoch = target;
    final ChartData chart;
    switch (k) {
      case Kind.transit:
        chart = engine.at(target);
      case Kind.secondaryProgression:
        epoch = engine.progressedTime(birth, target);
        chart = engine.progressed(birth, target);
      case Kind.solarArc:
        chart = engine.solarArc(birth, target);
      case Kind.solarReturn:
      case Kind.lunarReturn:
        epoch = engine.nextReturn(birth, target, k == Kind.solarReturn ? 0 : 1);
        chart = engine.at(epoch);
      default:
        throw ArgumentError(k);
    }
    return ChartLayer.fromChart(
      id: k.name,
      label: methods[k]!,
      kind: k,
      utc: epoch,
      chart: chart,
    );
  }
}

class ChartScene {
  final ChartLayers data;
  final List<ChartMark> marks;
  final List<String> warnings;
  ChartScene(this.data, Iterable<ChartMark> marks, Iterable<String> warnings)
    : marks = List.unmodifiable(marks),
      warnings = List.unmodifiable(warnings);
}

Future<ChartScene> loadScene(
  ChartRequest request,
  List<Kind> kinds,
  Kind reference,
  DateTime target,
  bool extras,
  bool pairs,
  bool Function() current,
) async {
  final prefs = await SharedPreferences.getInstance();
  final formulas =
      extras ? await UranianFormulaStore.load() : <SavedUranianFormula>[];
  final selected = prefs.getStringList('catalogSelection') ?? [];
  final excluded = prefs.getStringList('uranian.layers.excluded.v1') ?? [];
  final enabled =
      prefs.getStringList('uranian.layers.hamburg.v1') ?? hamburgNames;
  final numbers = prefs.getStringList('uranian.layers.asteroids.v1') ?? [];
  final path = request.natal.settings.path;
  final entries = <String, CatalogEntry>{};
  final warnings = <String>[];
  if (extras) {
    for (final id in {...selected, for (final n in numbers) 'asteroid:$n'}) {
      if (id.startsWith('asteroid:'))
        entries[id] = asteroid(int.parse(id.substring(9)));
    }
    if (selected.any((s) => s.startsWith('star:'))) {
      for (final e in loadStars(path)) {
        if (selected.contains(e.key)) entries[e.key] = e;
      }
    }
    for (final id in selected) {
      if (!entries.containsKey(id))
        warnings.add('Katalog kaydı bulunamadı • $id');
    }
  }
  final layers = <ChartLayer>[], marks = <ChartMark>[];
  final positions = <String, double>{};
  for (final k in kinds) {
    // Yield between synchronous native calls. No second native worker is launched.
    await Future<void>.delayed(Duration.zero);
    if (!current()) throw StateError('İstek iptal edildi');
    final l = request.resolve(k, target);
    layers.add(l);
    final local = coreMarks(l).toList();
    final u = uranianIds[k];
    if (extras && k != Kind.composite) {
      final arc = k == Kind.solarArc;
      final sidereal = l.settings.ayanamsa != null;
      if (sidereal) warnings.add('${l.label} • Hamburg yalnız tropikal');
      if (!arc) {
        if (!sidereal) {
          final h = hamburgPoints(l.utc, path);
          warnings.addAll(
            h.errors.entries.map((e) => '${l.label} • ${e.key}: ${e.value}'),
          );
          for (final p in h.points) {
            local.add(
              ChartMark(
                l,
                'hamburg:${p.name}',
                p.name,
                p.longitude,
                speed: p.speed,
                detail: 'Hamburg',
              ),
            );
          }
        }
        if (entries.isNotEmpty) {
          final r = calculateCatalog(
            l.utc,
            path,
            entries.values.toList(),
            ayanamsa: l.settings.ayanamsa,
          );
          warnings.addAll(r.errors.values.map((e) => '${l.label} • $e'));
          for (final p in r.positions) {
            local.add(
              ChartMark(
                l,
                p.entry.key,
                p.entry.name,
                p.longitude,
                number: p.entry.number,
                speed: p.speed,
                detail:
                    '${p.entry.number == null ? "Sabit yildız • ${p.entry.query}" : "Küçük gezegen"} • ${p.backend}',
              ),
            );
          }
        }
      } else if (!sidereal) {
        final sun = l.planets.firstWhere((p) => p.name == 'Güneş');
        final delta = wrap(
          sun.longitude -
              request.natal.planets
                  .firstWhere((p) => p.name == 'Güneş')
                  .longitude,
        );
        for (final f in uranianCatalogLayer(
          UranianLayer.solarArc,
          request.natal.utc,
          path,
          hamburg: hamburgNames.toSet(),
          asteroids:
              entries.values.map((e) => e.number).whereType<int>().toSet(),
          solarArc: delta,
        )) {
          final n = int.tryParse(f.id.catalogId);
          local.add(
            ChartMark(
              l,
              n == null ? 'hamburg:${f.id.catalogId}' : 'asteroid:$n',
              n == null ? f.id.catalogId : asteroid(n).name,
              f.longitude,
              number: n,
            ),
          );
        }
        if (entries.values.any((e) => e.number == null))
          warnings.add('Solar arc • yildız desteği yok');
      } else {
        warnings.add('Sideral solar arc • katalog desteği yok');
      }
    } else if (extras) {
      warnings.add('Kompozit • ek katalog desteği yok');
    }
    marks.addAll(local);
    final eligible = <Planet>[];
    for (final m in local) {
      final kind = switch (m.id.split(':').first) {
        'point' => UranianFactorKind.personalPoint,
        'hamburg' => UranianFactorKind.hamburg,
        'asteroid' => UranianFactorKind.asteroid,
        'star' => UranianFactorKind.fixedStar,
        _ => UranianFactorKind.planet,
      };
      if (kind == UranianFactorKind.hamburg && !enabled.contains(m.name))
        continue;
      if (m.number != null && !numbers.contains('${m.number}')) continue;
      if (u != null) {
        final id =
            UranianFactorId(u, kind, m.id.substring(m.id.indexOf(':') + 1)).key;
        if (excluded.contains(id)) continue;
        if (l.settings.ayanamsa == null) positions[id] = m.longitude;
      }
      if (kind == UranianFactorKind.planet ||
          kind == UranianFactorKind.personalPoint)
        eligible.add(Planet(m.name, m.longitude, 0));
    }
    if (pairs) {
      for (final m in midpoints(eligible)) {
        final name = '${m.a.name}/${m.b.name}';
        marks.add(
          ChartMark(
            l,
            'midpoint:$name',
            name,
            m.longitude,
            detail: 'Orta nokta',
          ),
        );
      }
    }
  }
  final data = ChartLayers(layers, referenceId: reference.name);
  for (final f in formulas) {
    try {
      marks.add(
        ChartMark(
          data.reference,
          'formula:${f.id}',
          f.name,
          f.build().longitude(positions),
          detail: 'Formül • ${f.group}',
        ),
      );
    } catch (e) {
      warnings.add('${f.name} • $e');
    }
  }
  return ChartScene(data, marks, warnings);
}
