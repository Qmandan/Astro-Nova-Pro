import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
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
      warnings = List.unmodifiable(warnings) {
    final keys = <String>{};
    for (final mark in this.marks) {
      if (!data.layers.any((layer) => identical(layer, mark.layer))) {
        throw ArgumentError('Chart mark belongs to an unknown layer: ${mark.key}');
      }
      if (mark.id.trim().isEmpty || mark.name.trim().isEmpty ||
          !mark.longitude.isFinite ||
          (mark.speed != null && !mark.speed!.isFinite)) {
        throw ArgumentError('Invalid chart mark: ${mark.key}');
      }
      if (!keys.add(mark.key)) {
        throw ArgumentError('Duplicate chart mark: ${mark.key}');
      }
    }
  }
}

// Only plain snapshots cross the isolate boundary. Keep preferences, UI
// callbacks, native handles and cancellation checks on their owning side.
typedef _SceneInput =
    ({
      ChartRequest request,
      List<Kind> kinds,
      Kind reference,
      DateTime target,
      bool extras,
      bool pairs,
      List<SavedUranianFormula> formulas,
      List<String> selected,
      List<String> excluded,
      List<String> enabled,
      List<String> numbers,
    });

// Bound outstanding work during scrubbing. Superseded queued requests skip
// the worker. Never kill an isolate that might hold the native mutex.
Future<void> _tail = Future<void>.value();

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
  if (!current()) throw StateError('İstek iptal edildi');
  final _SceneInput job = (
    request: request,
    kinds: List.unmodifiable(kinds),
    reference: reference,
    target: target,
    extras: extras,
    pairs: pairs,
    formulas: List.unmodifiable(formulas),
    selected: List.unmodifiable(selected),
    excluded: List.unmodifiable(excluded),
    enabled: List.unmodifiable(enabled),
    numbers: List.unmodifiable(numbers),
  );
  if (!extras &&
      !pairs &&
      kinds.every((k) => k == Kind.natal || k == request.partner?.kind)) {
    return _buildScene(job);
  }
  final previous = _tail;
  final done = Completer<void>();
  _tail = done.future;
  try {
    await previous;
    if (!current()) throw StateError('İstek iptal edildi');
    final scene = await compute(_buildScene, job, debugLabel: 'ChartScene');
    if (!current()) throw StateError('İstek iptal edildi');
    return scene;
  } finally {
    done.complete();
  }
}

ChartScene _buildScene(_SceneInput input) {
  final (
    :request,
    :kinds,
    :reference,
    :target,
    :extras,
    :pairs,
    :formulas,
    :selected,
    :excluded,
    :enabled,
    :numbers,
  ) = input;
  final path = request.natal.settings.path;
  final entries = <String, CatalogEntry>{};
  final warnings = <String>[];
  if (extras) {
    for (final id in {...selected, for (final n in numbers) 'asteroid:$n'}) {
      if (id.startsWith('asteroid:')) {
        try {
          final entry = asteroid(int.parse(id.substring(9)));
          entries[entry.key] = entry;
        } on ArgumentError catch (e) {
          warnings.add('$id • $e');
        } on FormatException catch (e) {
          warnings.add('$id • $e');
        }
      }
    }
    if (selected.any((s) => s.startsWith('star:'))) {
      try {
        for (final e in loadStars(path)) {
          if (selected.contains(e.key)) entries[e.key] = e;
        }
      } catch (e) {
        warnings.add("Yıldız kataloğu • $e");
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
    final l = request.resolve(k, target);
    layers.add(l);
    final local = coreMarks(l).toList();
    final u = uranianIds[k];
    if (extras) _addCatalog(request, l, entries.values, local, warnings);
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
        // Only factors produced by the existing Uranian engines may
        // participate. Vertex, derived south node and stars are visual here.
        final supported = switch (kind) {
          UranianFactorKind.planet => l.planets.any((p) => p.name == m.name),
          UranianFactorKind.personalPoint => const {
            'ASC',
            'MC',
            'Aries',
          }.contains(m.name),
          UranianFactorKind.asteroid || UranianFactorKind.hamburg => true,
          _ => false,
        };
        if (supported && l.settings.ayanamsa == null)
          positions[id] = m.longitude;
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

// Keep strict scan/catalog APIs unchanged. A chart can present a partial
// report with named failures, while calculations never receive substitutes.
void _addCatalog(
  ChartRequest request,
  ChartLayer layer,
  Iterable<CatalogEntry> entries,
  List<ChartMark> marks,
  List<String> warnings,
) {
  final path = request.natal.settings.path;
  final directed = layer.kind == Kind.solarArc;
  final sidereal = layer.settings.ayanamsa;
  void warn(String message) => warnings.add('${layer.label} • $message');
  if (layer.kind == Kind.composite) {
    warn('Ek katalog desteği yok');
    return;
  }
  if (directed && sidereal != null) {
    warn('Sideral katalog desteği yok');
    return;
  }
  final epoch = directed ? request.natal.utc : layer.utc;
  double sun(ChartLayer l) =>
      l.planets.firstWhere((p) => p.name == 'Güneş').longitude;
  final arc = directed ? wrap(sun(layer) - sun(request.natal)) : null;
  double position(double x) =>
      arc == null ? x : uranianCatalogLongitude(x, arc);
  if (sidereal == null) {
    try {
      final h = hamburgPoints(epoch, path);
      for (final name in hamburgNames) {
        final p = h.points.where((p) => p.name == name).firstOrNull;
        if (p == null || h.errors.containsKey(name)) {
          warn('$name • ${h.errors[name] ?? "Hesaplanamadı"}');
          continue;
        }
        marks.add(
          ChartMark(
            layer,
            'hamburg:$name',
            name,
            position(p.longitude),
            speed: directed ? null : p.speed,
            detail: 'Hamburg',
          ),
        );
      }
    } on FileSystemException catch (e) {
      warn('seorbel.txt • $e');
    } on StateError catch (e) {
      warn('Hamburg (${hamburgNames.join(", ")}) • $e');
    }
  } else {
    warn('Hamburg yalnız tropikal');
  }
  final available = <CatalogEntry>[];
  for (final e in entries) {
    if (directed && e.number == null) {
      warn('${e.name} • Yıldız desteği yok');
      continue;
    }
    available.add(e);
  }
  // Bound one native critical section, including for user-added catalogs.
  for (var i = 0; i < available.length; i += 16) {
    final batch = available.skip(i).take(16).toList();
    final report = calculateCatalog(epoch, path, batch, ayanamsa: sidereal);
    for (final e in report.errors.entries) {
      warn('${e.key} • ${e.value}');
    }
    for (final p in report.positions) {
      marks.add(
        ChartMark(
          layer,
          p.entry.key,
          p.entry.name,
          position(p.longitude),
          number: p.entry.number,
          speed: directed ? null : p.speed,
          detail:
              '${p.entry.number == null ? "Sabit yıldız • ${p.entry.query}" : "Küçük gezegen"} • ${p.backend}',
        ),
      );
    }
  }
}
