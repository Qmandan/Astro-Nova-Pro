import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:flutter_test/flutter_test.dart';
import '../lib/catalog.dart';
import '../lib/catalog_engine.dart';
import '../lib/ephemeris.dart';
import '../lib/hamburg.dart';
import '../lib/stellar_analysis.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_layers_panel.dart';

final epoch = DateTime.utc(2024, 2, 29, 12, 3);
const star = CatalogEntry('Regulus', ',alLeo');

List<double> sample(EngineSettings settings, String system) {
  final e = Ephemeris();
  final chart = settings.calculate(e, epoch, 38, 27, system);
  return [
    for (final p in chart.planets) ...[p.longitude, p.latitude!, p.speed],
    ...chart.houses,
    chart.asc,
    chart.mc,
    e.solarRa(epoch, settings),
    e.moonAboveHorizon(epoch, settings, 38, 27) ? 1 : 0,
  ];
}

List<double> catalogSample(String path, Ayanamsa? sid) {
  final c = calculateCatalog(epoch, path, [asteroid(5), star], ayanamsa: sid);
  if (c.errors.isNotEmpty) throw StateError(c.errors.toString());
  final h = hamburgPoints(epoch, path);
  if (h.errors.isNotEmpty) throw StateError(h.errors.toString());
  return [
    for (final p in c.positions) ...[p.longitude, p.speed, p.ra, p.declination],
    for (final p in h.points) p.longitude,
  ];
}

Future<List<List<double>>> runBatch(
  List<EngineSettings> settings,
  String path,
  int offset,
) => Isolate.run(() {
  final rows = <List<double>>[];
  for (var i = 0; i < 24; i++) {
    final j = (i + offset) % settings.length;
    rows.add(sample(settings[j], j.isEven ? 'P' : 'W'));
    rows.add(catalogSample(path, settings[j].ayanamsa));
  }
  return rows;
});

Future<DateTime> scan(String path) async {
  final a =
      UranianFactorId(
        UranianLayer.natal,
        UranianFactorKind.planet,
        'Güneş',
      ).key;
  final b =
      UranianFactorId(
        UranianLayer.transit,
        UranianFactorKind.planet,
        'Güneş',
      ).key;
  final result = await runUranianScanWorker(
    DateTime.utc(1980, 1, 1, 12),
    DateTime.utc(2023, 12, 28),
    DateTime.utc(2024, 1, 5),
    38,
    27,
    'P',
    const EngineSettings(),
    path,
    UranianFormula('cross', [FormulaTerm(b, 1)], dial: 360, orb: 0),
    a,
    2,
    1,
  );
  return result.contacts.single.utc;
}

void main() {
  final env = Platform.environment;
  final path = env['ASTRO_EPHE_PATH'] ?? '';
  group('Native process gate', () {
    test(
      'Mixed settings and a simultaneous scan match serial baselines',
      () async {
        final settings = [
          const EngineSettings(),
          EngineSettings(
            path: path,
            mode: EphemerisMode.swiss,
            ayanamsa: Ayanamsa.lahiri,
            nodeMode: LunarNodeMode.meanNode,
          ),
          EngineSettings(
            path: path,
            mode: EphemerisMode.swiss,
            meanHouses: true,
          ),
          const EngineSettings(ayanamsa: Ayanamsa.raman),
          if (env['ASTRO_JPL_PATH'] != null)
            EngineSettings(
              path: env['ASTRO_JPL_PATH']!,
              mode: EphemerisMode.jpl,
              jplFile: env['ASTRO_JPL_FILE'] ?? 'de440.eph',
            ),
        ];
        final expected = [
          for (var i = 0; i < settings.length; i++)
            [
              sample(settings[i], i.isEven ? 'P' : 'W'),
              catalogSample(path, settings[i].ayanamsa),
            ],
        ];
        final contact = await scan(path);
        final worker = scan(path);
        final results = await Future.wait([
          for (var i = 0; i < 6; i++) runBatch(settings, path, i),
        ]);
        expect(await worker, contact);
        for (var i = 0; i < results.length; i++) {
          for (var j = 0; j < 24; j++) {
            expect(
              results[i].sublist(2 * j, 2 * j + 2),
              expected[(i + j) % settings.length],
              reason: 'worker $i request $j',
            );
          }
        }
        print(
          'Mixed requests: 144 charts, 144 catalog and Hamburg batches, 1 parallel scan, ${settings.length} configurations',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
    test(
      'A failed JPL selection and nested errors release the mutex',
      () async {
        final valid = EngineSettings(path: path, mode: EphemerisMode.swiss);
        final expected = sample(valid, 'P');
        expect(
          () => sample(
            EngineSettings(
              path: path,
              mode: EphemerisMode.jpl,
              jplFile: 'de999999.eph',
            ),
            'P',
          ),
          throwsStateError,
        );
        expect(
          () => withSwiss(
            valid,
            () => withSwiss(const EngineSettings(), () => 0),
          ),
          throwsStateError,
        );
        expect(await Isolate.run(() => sample(valid, 'P')), expected);
      },
    );
    test(
      'Same star identifier does not retain data from a different directory',
      () async {
        final dir = Directory.systemTemp.createTempSync('astro-stars-');
        try {
          final line = File('$path/sefstars.txt')
              .readAsLinesSync(encoding: latin1)
              .firstWhere((l) => l.startsWith('Regulus '));
          final fields = line.split(',');
          fields[3] = '11';
          fields[13] = '3.5';
          File(
            '${dir.path}/sefstars.txt',
          ).writeAsStringSync('${fields.join(",")}\n');
          List<double> read(String folder) {
            final result = calculateCatalog(epoch, folder, [star]);
            final p = result.positions.single;
            return [p.longitude, starMagnitude(p, folder)];
          }

          final a = read(path), b = read(dir.path);
          expect(b.first, isNot(a.first));
          expect(b.last, 3.5);
          expect(read(path), a);
          final futures = [
            for (var i = 0; i < 4; i++)
              Isolate.run(
                () => [
                  for (var n = 0; n < 8; n++)
                    read((n + i).isEven ? path : dir.path),
                ],
              ),
          ];
          final batches = await Future.wait(futures);
          for (var i = 0; i < batches.length; i++) {
            for (var n = 0; n < 8; n++) {
              expect(batches[i][n], (n + i).isEven ? a : b);
            }
          }
        } finally {
          dir.deleteSync(recursive: true);
        }
      },
    );
  }, skip: env['ASTRO_NATIVE_TEST'] != '1');
}
