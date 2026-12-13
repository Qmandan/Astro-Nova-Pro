import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/catalog.dart';
import '../lib/chart_layers.dart';
import '../lib/chart_session.dart';
import '../lib/chart_studio.dart';
import '../lib/ephemeris.dart';
import '../lib/layered_chart_wheel.dart';
import '../lib/predictive.dart';
import '../lib/relationship.dart';
import '../lib/relationship_panel.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_formula_store.dart';
import '../lib/uranian_layer_catalog.dart';
import '../lib/uranian_layers.dart';

final birth = DateTime.utc(2000, 1, 1, 12), target = DateTime.utc(2024, 2, 1);
final path = Platform.environment['ASTRO_EPHE_PATH'] ?? '';
ChartRequest request([String? folder]) {
  final settings = EngineSettings(
    mode: EphemerisMode.swiss,
    path: folder ?? path,
  );
  return ChartRequest(
    settings.calculate(Ephemeris(), birth, 38, 27, 'P'),
    birth,
    38,
    27,
    'P',
    'A',
    {},
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'Dense triple list exposes every identity and opens the last card',
    (t) async {
      final chart = ChartData([], List.generate(12, (i) => i * 30.0), 0, 90);
      final r = ChartRequest(chart, birth, 0, 0, 'P', 'Dense', {});
      await t.pumpWidget(
        MaterialApp(
          home: ChartStudio(
            r,
            loader: (r, kinds, ref, target, x, y, current) async {
              final layers = [
                for (final k in kinds)
                  ChartLayer.fromChart(
                    id: k.name,
                    label: methods[k]!,
                    kind: k,
                    utc: birth,
                    chart: chart,
                  ),
              ];
              return ChartScene(ChartLayers(layers, referenceId: ref.name), [
                for (final l in layers)
                  for (var i = 0; i < 32; i++)
                    ChartMark(l, '$i', '${l.label} $i', 359),
              ], []);
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final name in ['Transit', 'Solar arc']) {
        await t.tap(find.text(name));
        await t.pumpAndSettle();
      }
      final finder = find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is LayeredChartWheel,
      );
      final wheel = t.widget<CustomPaint>(finder).painter as LayeredChartWheel;
      final size = t.getSize(finder);
      expect(wheel.marks.length, 96);
      for (final h in wheel.layout(size)) {
        expect(wheel.hits(size, h.anchor), contains(h.mark));
      }
      final last = find.byKey(const ValueKey('solarArc/31'));
      await t.scrollUntilVisible(
        last,
        420,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(last);
      await t.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Solar arc 31'),
        ),
        findsOneWidget,
      );
    },
  );
  group(
    'Chart native acceptance',
    () {
      test(
        'A missing middle Hamburg row never relabels later bodies',
        () async {
          final dir = Directory.systemTemp.createTempSync('hamburg-row-');
          try {
            for (final file in ['sepl_18.se1', 'semo_18.se1', 'seas_18.se1']) {
              File('$path/$file').copySync('${dir.path}/$file');
            }
            final source = File(
              '$path/seorbel.txt',
            ).readAsLinesSync(encoding: latin1);
            final fixture = File('${dir.path}/seorbel.txt');
            Future<ChartScene> load(String folder) => loadScene(
              request(folder),
              [Kind.solarArc],
              Kind.solarArc,
              target,
              true,
              false,
              () => true,
            );
            final reference = await load(path);
            final expected = {
              for (final m in reference.marks.where(
                (m) => m.id.startsWith('hamburg:'),
              ))
                m.id: m.longitude,
            };
            expect(expected.length, 8);
            expected.remove('hamburg:Hades');
            for (final remove in [true, false]) {
              final lines = [
                for (final row in source)
                  if (!row.contains('Hades'))
                    row
                  else if (!remove)
                    row.replaceFirst('0.00245', '1.50245'),
              ];
              fixture.writeAsStringSync(
                '${lines.join("\n")}\n',
                encoding: latin1,
              );
              final partial = await load(dir.path);
              expect(partial.warnings.single, contains('Hades'));
              expect({
                for (final m in partial.marks.where(
                  (m) => m.id.startsWith('hamburg:'),
                ))
                  m.id: m.longitude,
              }, expected);
            }
          } finally {
            dir.deleteSync(recursive: true);
          }
        },
      );
      test(
        'Solar arc preserves valid bodies when a file and seorbel are missing',
        () async {
          final dir = Directory.systemTemp.createTempSync('partial-chart-');
          try {
            for (final file in ['sepl_18.se1', 'semo_18.se1', 'seas_18.se1']) {
              File('$path/$file').copySync('${dir.path}/$file');
            }
            final r = request(dir.path);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setStringList('catalogSelection', [
              'asteroid:1',
              'asteroid:5',
            ]);
            final s = await loadScene(
              r,
              [Kind.natal, Kind.solarArc],
              Kind.solarArc,
              target,
              true,
              false,
              () => true,
            );
            final arc = s.marks.where((m) => m.layer.kind == Kind.solarArc);
            expect(arc.where((m) => m.number == 1), hasLength(1));
            expect(
              arc.where((m) => m.number == 5 || m.id.startsWith('hamburg:')),
              isEmpty,
            );
            expect(arc.where((m) => m.name == 'Güneş'), hasLength(1));
            expect(
              s.warnings,
              contains(
                predicate<String>(
                  (w) => w.contains('Solar arc') && w.contains('asteroid:5'),
                ),
              ),
            );
            expect(
              s.warnings,
              contains(
                predicate<String>(
                  (w) => w.contains('Solar arc') && w.contains('seorbel.txt'),
                ),
              ),
            );
            expect(s.data.layers, hasLength(2));
            expect(
              () => uranianCatalogLayer(
                UranianLayer.solarArc,
                birth,
                dir.path,
                asteroids: {1, 5},
                solarArc: 1,
              ),
              throwsStateError,
            );
          } finally {
            dir.deleteSync(recursive: true);
          }
        },
      );
      test(
        'Stored cross-layer IDs reproduce strict Uranian results regardless of visibility',
        () async {
          final r = request(),
              engine = Predictive(
                Ephemeris(),
                38,
                27,
                'P',
                settings: r.natal.settings,
              );
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList('uranian.layers.asteroids.v1', ['5']);
          final layers = {
            UranianLayer.natal,
            UranianLayer.solarArc,
            UranianLayer.progressed,
          };
          final factors = [
            ...calculateUranianLayers(engine, birth, target, layers),
            ...calculateUranianCatalogLayers(
              engine,
              birth,
              target,
              layers,
              path,
              hamburg: {'Cupido'},
              asteroids: {5},
            ),
          ];
          final positions = uranianFactorPositions(factors);
          String key(UranianLayer l, String name) =>
              factors
                  .singleWhere((f) => f.id.layer == l && f.id.catalogId == name)
                  .id
                  .key;
          final record = SavedUranianFormula(
            id: 'mixed',
            name: 'mixed',
            dial: 90,
            orb: 1,
            terms: [
              FormulaTerm(key(UranianLayer.natal, 'ASC'), 1),
              FormulaTerm(key(UranianLayer.progressed, 'Güneş'), 1),
              FormulaTerm(key(UranianLayer.solarArc, 'Cupido'), -1),
              FormulaTerm(key(UranianLayer.solarArc, '5'), 1),
            ],
          );
          await UranianFormulaStore.save([record]);
          final expected = record.build().longitude(positions);
          Future<ChartScene> read() => loadScene(
            r,
            [Kind.natal, Kind.solarArc, Kind.secondaryProgression],
            Kind.natal,
            target,
            true,
            false,
            () => true,
          );
          for (final hidden in [
            <String>[],
            ['Cupido'],
          ]) {
            await prefs.setStringList('chart.display.hiddenHamburg.v1', hidden);
            final s = await read();
            expect(s.warnings, isEmpty);
            expect(
              s.marks.singleWhere((m) => m.id == 'formula:mixed').longitude,
              expected,
            );
          }
          await prefs.setStringList('uranian.layers.hamburg.v1', []);
          final s = await read();
          expect(s.marks.where((m) => m.id == 'formula:mixed'), isEmpty);
          expect(s.warnings.single, contains('Cupido'));
        },
      );
      test(
        'Worker allows event loop progress during returns and 88-body playback',
        () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList('catalogSelection', [
            for (final n in asteroidNames.keys) 'asteroid:$n',
          ]);
          final r = request();
          final watch = Stopwatch()..start();
          int ticks = 0, last = 0, maxGap = 0;
          void beat() {
            final now = watch.elapsedMicroseconds;
            final gap = now - last;
            if (gap > maxGap) maxGap = gap;
            last = now;
            ticks++;
          }

          final timer = Timer.periodic(
            const Duration(milliseconds: 2),
            (_) => beat(),
          );
          try {
            for (var i = 0; i < 4; i++) {
              final before = watch.elapsedMilliseconds;
              final s = await loadScene(
                r,
                [Kind.transit, Kind.solarReturn, Kind.lunarReturn],
                Kind.transit,
                target.add(Duration(days: i)),
                true,
                false,
                () => true,
              );
              expect(s.warnings, isEmpty);
              expect(s.marks.where((m) => m.number != null), hasLength(264));
              expect(s.data.reference.utc, target.add(Duration(days: i)));
              print('frame=$i elapsedMs=${watch.elapsedMilliseconds - before}');
            }
            expect(ticks, greaterThan(0));
            beat();
            print(
              '4 scenes totalMs=${watch.elapsedMilliseconds} heartbeatTicks=${ticks - 1} maxGapUs=$maxGap',
            );
          } finally {
            timer.cancel();
          }
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );
      test(
        'Rapid replacements cancel queued jobs and preserve latest epoch',
        () async {
          final r = request();
          var latest = 0;
          Future<ChartScene?> run(int i) async {
            try {
              return await loadScene(
                r,
                [Kind.transit, Kind.solarReturn],
                Kind.transit,
                target.add(Duration(hours: i)),
                false,
                false,
                () => latest == i,
              );
            } on StateError catch (e) {
              if (!e.toString().contains('iptal')) rethrow;
              return null;
            }
          }

          final jobs = [run(0)];
          await Future<void>.delayed(Duration.zero);
          for (var i = 1; i < 14; i++) {
            latest = i;
            jobs.add(run(i));
          }
          final results = await Future.wait(jobs);
          expect(
            results.whereType<ChartScene>().single.data.reference.utc,
            target.add(const Duration(hours: 13)),
          );
          expect(r.natal.utc, birth);
        },
      );
      for (final mode
          in {
            'Sinastri': Kind.relationship,
            'Kompozit': Kind.composite,
            'Davison': Kind.davison,
          }.entries) {
        testWidgets(
          'Relationship panel sends correct ${mode.key} layer and epoch',
          (t) async {
            await t.binding.setSurfaceSize(const Size(600, 1400));
            addTearDown(() => t.binding.setSurfaceSize(null));
            final r = request(), settings = r.natal.settings, e = Ephemeris();
            final a = settings.calculate(e, birth, 38, 27, 'P');
            final b = settings.calculate(e, target, 41, 29, 'P');
            await t.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: RelationshipPanel(
                      natal: a,
                      birth: birth,
                      lat: 38,
                      lon: 27,
                      system: 'P',
                      orbs: const {},
                    ),
                  ),
                ),
              ),
            );
            await t.tap(find.text('İlişki ve özel haritalar'));
            await t.pumpAndSettle();
            if (mode.key != 'Sinastri') {
              await t.tap(find.text('Sinastri'));
              await t.pumpAndSettle();
              await t.tap(find.text(mode.key).last);
              await t.pumpAndSettle();
            }
            final inputs = [target.toIso8601String(), '41', '29'];
            for (var i = 0; i < 3; i++) {
              await t.enterText(find.byType(TextField).at(i), inputs[i]);
            }
            await t.tap(find.text('Hesapla'));
            await t.pumpAndSettle();
            await t.tap(find.text('İlişki katmanları'));
            await t.pumpAndSettle();
            final layer =
                t
                    .widget<ChartStudio>(find.byType(ChartStudio))
                    .request
                    .partner!;
            final time =
                mode.value == Kind.davison
                    ? davisonTime(birth, target)
                    : target;
            final g = geographicMidpoint(38, 27, 41, 29);
            final expected =
                mode.value == Kind.davison
                    ? settings.calculate(e, time, g.first, g.last, 'P')
                    : mode.value == Kind.composite
                    ? composite(a, b)
                    : b;
            expect(layer.kind, mode.value);
            expect(layer.utc, time);
            expect(layer.houses, expected.houses);
            expect(
              layer.planets.map((p) => p.longitude),
              expected.planets.map((p) => p.longitude),
            );
            expect(
              find.text(
                mode.value == Kind.composite
                    ? 'Kompozit • sentetik'
                    : time.toString(),
              ),
              findsOneWidget,
            );
          },
        );
      }
    },
    skip: Platform.environment['ASTRO_NATIVE_TEST'] != '1',
  );
}
