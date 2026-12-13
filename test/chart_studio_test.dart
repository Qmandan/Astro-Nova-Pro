import 'package:astro_nova_pro/uranian_factor.dart';
import 'package:astro_nova_pro/uranian_formula.dart';
import 'package:astro_nova_pro/uranian_formula_store.dart';
import 'dart:async';
import 'dart:io';
import 'package:astro_nova_pro/chart_layers.dart';
import 'package:astro_nova_pro/chart_session.dart';
import 'package:astro_nova_pro/chart_studio.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/layered_chart_wheel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final birth = DateTime.utc(2000);
ChartRequest sample(String name) => ChartRequest(
  ChartData(
    [Planet('Ay', 359.9, -1), Planet('Güneş', 359.9, 1)],
    List.generate(12, (i) => i * 30.0),
    30,
    105,
  ),
  birth,
  0,
  0,
  'P',
  name,
  {0: 8},
);
ChartScene scene(ChartRequest r) => ChartScene(
  ChartLayers([r.natal], referenceId: 'natal'),
  coreMarks(r.natal),
  [],
);
Widget app(ChartStudio studio) =>
    MaterialApp(theme: ThemeData.dark(), home: studio);
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('Stable glyphs, wraparound, opposite and co-rotation', () {
    expect(chartGlyph('Ay'), '☽');
    expect(chartGlyph('Güneş'), '☉');
    expect(chartGlyph('Unknown'), 'Unknown');
    Offset point(double a, double b) =>
        layeredChartPoint(Offset.zero, 100, a, b);
    expect((point(359, 2) - point(369, 12)).distance, lessThan(1e-9));
    expect((point(1, 0) + point(181, 0)).distance, lessThan(1e-9));
    for (final p in dialPeriods) {
      expect(projection(360, p), 0);
      expect(projection(-p / 4, p), closeTo(270, 1e-9));
      final s = scene(sample('A')), m = s.marks.first;
      final w = LayeredChartWheel(
        s.data,
        period: p,
        pointer: .1,
        interval: p,
        orb: .21,
      );
      expect(w.contact(m), isTrue);
      expect(w.contact(ChartMark(m.layer, 'x', 'x', p + .1)), isTrue);
      expect(w.contact(ChartMark(m.layer, 'z', 'z', p / 2 + .1)), isFalse);
      expect(m.longitude, 359.9);
    }
  });
  test('Dense triple rings keep every true anchor selectable', () {
    final layers = [
      for (var i = 0; i < 3; i++)
        ChartLayer.fromChart(
          id: '$i',
          label: '$i',
          kind: Kind.transit,
          utc: birth,
          chart: ChartData(
            [],
            List.generate(12, (j) => 30.0 * j),
            i * 15.0,
            90,
          ),
        ),
    ];
    final marks = [
      for (final l in layers)
        for (var i = 0; i < 32; i++) ChartMark(l, '$i', 'test $i', 359),
    ];
    final w = LayeredChartWheel(
      ChartLayers(layers, referenceId: '1'),
      marks: marks,
    );
    const size = Size.square(320);
    final layout = w.layout(size);
    expect(layout.length, 96);
    for (final h in layout) {
      expect(w.hits(size, h.anchor), contains(h.mark));
    }
    expect(w.hits(size, layout.first.anchor).length, greaterThanOrEqualTo(32));
    expect(w.hits(size, layout.first.box!.center), contains(marks.first));
  });
  test('UTC calendar clamp and carry without changing natal epoch', () {
    expect(
      advanceUtc(DateTime.utc(2024, 1, 31, 23, 59), StepUnit.ay, 1),
      DateTime.utc(2024, 2, 29, 23, 59),
    );
    expect(
      advanceUtc(DateTime.utc(2024, 2, 29), StepUnit.yil, -1),
      DateTime.utc(2023, 2, 28),
    );
    expect(
      advanceUtc(birth, StepUnit.dakika, -1),
      DateTime.utc(1999, 12, 31, 23, 59),
    );
    expect(
      advanceUtc(birth, StepUnit.saat, 24),
      advanceUtc(birth, StepUnit.gun, 1),
    );
  });
  testWidgets('Rapid navigation and profile replacement discard stale loads', (
    t,
  ) async {
    final queue = <Completer<ChartScene>>[];
    Widget build(ChartRequest r) => app(
      ChartStudio(
        r,
        loader: (r, k, ref, date, x, y, current) {
          final c = Completer<ChartScene>();
          queue.add(c);
          return c.future;
        },
      ),
    );
    final a = sample('A'), b = sample('B');
    await t.pumpWidget(build(a));
    await t.pump();
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byTooltip('İleri'));
      await t.pump();
    }
    await t.pumpWidget(build(b));
    await t.pump();
    expect(queue.length, 4);
    queue.last.complete(scene(b));
    await t.pump();
    for (final c in queue.take(3)) {
      c.complete(scene(a));
    }
    await t.pumpAndSettle();
    final wheel =
        t
            .widgetList<CustomPaint>(find.byType(CustomPaint))
            .map((p) => p.painter)
            .whereType<LayeredChartWheel>()
            .single;
    expect(wheel.data.reference, same(b.natal));
    expect(a.natal.utc, birth);
    await t.tap(find.byTooltip('Oynat'));
    await t.pump(const Duration(milliseconds: 1050));
    expect(queue.length, 5);
    await t.pumpWidget(const SizedBox());
    queue.last.complete(scene(b));
    await t.pump();
    expect(t.takeException(), isNull);
  });
  testWidgets(
    'Overlap choice opens the correct offline card and preserves notes',
    (t) async {
      final r = sample('A');
      await t.pumpWidget(app(ChartStudio(r)));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Tam ekran'));
      await t.pumpAndSettle();
      final f = find.byWidgetPredicate(
        (x) => x is CustomPaint && x.painter is LayeredChartWheel,
      );
      final w = t.widget<CustomPaint>(f).painter as LayeredChartWheel;
      await t.tapAt(t.getTopLeft(f) + w.layout(t.getSize(f)).first.anchor);
      await t.pumpAndSettle();
      await t.tap(find.text('Ay'));
      await t.pumpAndSettle();
      expect(find.text('Ay'), findsOneWidget);
      expect(find.textContaining('℞'), findsOneWidget);
      await t.enterText(find.byType(TextField).last, 'not 19');
      await t.tap(find.text('Kaydet'));
      await t.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('catalog.info.v1.planet:Ay.notes'), 'not 19');
      expect(prefs.getString('catalog.info.v1.planet:Güneş.notes'), isNull);
    },
  );
  testWidgets('Manual pointer is independent of dial and frame', (t) async {
    await t.binding.setSurfaceSize(const Size(420, 1450));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final r = sample('manual');
    await t.pumpWidget(app(ChartStudio(r)));
    await t.pumpAndSettle();
    final f = find.byWidgetPredicate(
      (x) => x is CustomPaint && x.painter is LayeredChartWheel,
    );
    LayeredChartWheel painter() =>
        t.widget<CustomPaint>(f).painter as LayeredChartWheel;
    final before = painter().layout(t.getSize(f)).first.anchor;
    await t.tap(find.text('Manuel eksen'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).first, '359');
    await t.enterText(find.byType(TextFormField).last, '54');
    await t.tap(find.text('Uygula'));
    await t.pumpAndSettle();
    expect(painter().pointer, 359.9);
    expect(painter().layout(t.getSize(f)).first.anchor, before);
    await t.tap(find.text('Kadran 360°'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kadran 22,5°').last);
    await t.pumpAndSettle();
    expect(painter().period, 22.5);
    expect(painter().pointer, 359.9);
    expect(painter().marks.first.longitude, 359.9);
  });
  test(
    'Hidden Hamburg does not remove formula inputs, exclusions do',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('chart.display.hiddenHamburg.v1', ['Cupido']);
      await prefs.setStringList('catalogSelection', [
        'asteroid:2',
        'star:,alLeo',
      ]);
      final id =
          UranianFactorId(
            UranianLayer.natal,
            UranianFactorKind.hamburg,
            'Cupido',
          ).key;
      await UranianFormulaStore.save([
        SavedUranianFormula(
          id: 'test',
          name: 'C',
          dial: 90,
          orb: 1,
          terms: [FormulaTerm(id, 1)],
        ),
      ]);
      final settings = EngineSettings(
        mode: EphemerisMode.swiss,
        path: Platform.environment['ASTRO_EPHE_PATH']!,
      );
      final r = ChartRequest(
        settings.calculate(Ephemeris(), birth, 0, 0, 'P'),
        birth,
        0,
        0,
        'P',
        'A',
        {},
      );
      Future<ChartScene> read() => loadScene(
        r,
        [Kind.natal],
        Kind.natal,
        birth,
        true,
        false,
        () => true,
      );
      final a = await read();
      expect(a.warnings, isEmpty);
      expect(a.marks.singleWhere((m) => m.id == 'asteroid:2').number, 2);
      expect(a.marks.singleWhere((m) => m.id == 'star:,alLeo').name, 'Regulus');
      final pos = a.marks.singleWhere((m) => m.name == 'Cupido').longitude;
      expect(
        a.marks.singleWhere((m) => m.id == 'formula:test').longitude,
        closeTo(pos, 1e-10),
      );
      await prefs.setStringList('uranian.layers.excluded.v1', [id]);
      final b = await read();
      expect(b.marks.any((m) => m.id == 'formula:test'), isFalse);
      expect(b.warnings.single, contains('Eksik'));
    },
    skip: Platform.environment['ASTRO_NATIVE_TEST'] != '1',
  );
  test(
    'Native layer adapters keep natal snapshot and actual epochs',
    () async {
      final settings = EngineSettings(
        mode: EphemerisMode.swiss,
        path: Platform.environment['ASTRO_EPHE_PATH']!,
      );
      final natal = settings.calculate(Ephemeris(), birth, 40, 29, 'P');
      final r = ChartRequest(natal, birth, 40, 29, 'P', 'A', {});
      final t = DateTime.utc(2024);
      for (final k in methods.keys.skip(1)) {
        final layer = r.resolve(k, t);
        expect(layer.planets.length, natal.planets.length);
        if (k == Kind.solarReturn || k == Kind.lunarReturn)
          expect(layer.utc.isBefore(t), isFalse);
        if (k == Kind.secondaryProgression)
          expect(layer.utc.isBefore(t), isTrue);
      }
      final result = await loadScene(
        r,
        [Kind.natal, Kind.transit, Kind.solarArc],
        Kind.transit,
        t,
        true,
        true,
        () => true,
      );
      expect(result.marks.where((m) => m.id.startsWith('hamburg:')).length, 24);
      expect(result.warnings, isEmpty);
      expect(r.natal.utc, birth);
    },
    skip: Platform.environment['ASTRO_NATIVE_TEST'] != '1',
  );
}
