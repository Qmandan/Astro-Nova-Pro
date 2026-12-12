import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/graph_ephemeris.dart';
import 'package:astro_nova_pro/dynamic_report.dart';
import 'package:astro_nova_pro/ephemeris.dart';

void main() {
  final t = DateTime.utc(2026), end = tPlus(3);
  ChartData chart(double x) =>
      ChartData([Planet('T', x, 1)], List.filled(12, 0), 0, 90);

  test('station on sample does not lose direct to retrograde change', () {
    final report = DynamicReport((d) {
      final x = d.difference(t).inSeconds / 3600 - 3;
      return ChartData(
        [Planet('T', 1 - x * x, -48 * x)],
        List.filled(12, 0),
        0,
        90,
      );
    });
    final events = report.scan(t, tPlus(6), chart(0), {0: 2}, {'T'});
    expect(
      events.where((e) => e.label.endsWith('Retro başlangıcı')).single.utc,
      tPlus(3),
    );
    expect(events.where((e) => e.label.endsWith('kesin açı')), hasLength(2));
    expect(timeSpans(events, t, tPlus(6)), hasLength(1));
  });
  test('opposition has one target at fractional longitude', () {
    final events = DynamicReport(
      (d) => chart(179.1 + d.difference(t).inSeconds / 3600),
    ).scan(t, end, chart(0.1), {180: 0.5}, {'T'});
    expect(events.where((e) => e.label.endsWith('kesin açı')), hasLength(1));
  });
  for (final direction in [1, -1]) {
    test('overlapping orb union $direction', () {
      final events = DynamicReport(
        (d) => chart(direction * (d.difference(t).inSeconds / 216 - 25)),
      ).scan(t, end, chart(0), {10: 12}, {'T'});
      expect(events.where((e) => e.label.contains('kesin açı')), hasLength(2));
      final span = timeSpans(events, t, end).single;
      expect(span.start.difference(t).inSeconds, closeTo(648, 1));
      expect(end.difference(span.end).inSeconds, closeTo(648, 1));
    });
  }
  test('entry at sample endpoint and clipped finish', () {
    final events = DynamicReport(
      (d) => chart(d.difference(t).inSeconds / 3600 - 5),
    ).scan(t, end, chart(0), {0: 2}, {'T'});
    expect(timeSpans(events, t, end).single.clippedEnd, isTrue);
  });
  test('repeated intervals and duplicate boundaries', () {
    final spans = timeSpans(
      [
        for (final h in [1, 1, 3, 5]) DynamicEvent(tPlus(h), 'A: orb girişi'),
        for (final h in [2, 2, 4]) DynamicEvent(tPlus(h), 'A: orb çıkışı'),
      ],
      t,
      tPlus(6),
      initiallyActive: {'B'},
    );
    expect(spans, hasLength(4));
    expect(spans.first.clippedStart && spans.first.clippedEnd, isTrue);
  });
  test('midpoint axis continuity through opposition', () {
    final input = [
      for (final i in [179, 181, 179])
        GraphSample(t, {'A': 0, 'B': i.toDouble()}),
    ];
    final axes = continuousAxes(input, 360);
    expect(axes.map((s) => s.positions['A/B']), [89.5, 90.5, 89.5]);
    expect(input.first.positions, hasLength(2));
  });
  test('all dials split both ways', () {
    for (final dial in graphDials) {
      expect(dialSegments(359, 1, dial), hasLength(2));
      expect(dialSegments(1, 359, dial), hasLength(2));
    }
  });
}

DateTime tPlus(int h) => DateTime.utc(2026, 1, 1, h);
