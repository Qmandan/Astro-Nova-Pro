import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/chart_layers.dart';
import 'package:astro_nova_pro/layered_chart_wheel.dart';

void main() {
  test('cardinal coordinates follow the existing zodiac orientation', () {
    const center = Offset(120, 100);
    void check(double lon, double asc, Offset expected) {
      final actual = layeredChartPoint(center, 80, lon, asc);
      expect(actual.dx, closeTo(expected.dx, 1e-9));
      expect(actual.dy, closeTo(expected.dy, 1e-9));
    }
    check(0, 0, const Offset(40, 100));
    check(90, 0, const Offset(120, 180));
    check(180, 0, const Offset(200, 100));
    check(270, 0, const Offset(120, 20));
    check(123, 123, const Offset(40, 100));
    check(483, 123, const Offset(40, 100));
  });

  test('folded periods preserve equivalent projected positions', () {
    for (final period in dialPeriods) {
      expect(projection(period / 4, period), closeTo(90, 1e-9));
      expect(projection(period * 1.25, period), closeTo(90, 1e-9));
      expect(projection(-period / 4, period), closeTo(270, 1e-9));
    }
  });

  test('all six Uranian dials have fixed north zero and wrap consistently', () {
    const center = Offset(120, 100);
    for (final period in dialPeriods) {
      void check(double longitude, Offset expected) {
        final actual = uranianDialPoint(center, 80, longitude, period);
        expect(actual.dx, closeTo(expected.dx, 1e-9));
        expect(actual.dy, closeTo(expected.dy, 1e-9));
      }
      check(0, const Offset(120, 20));
      check(period / 4, const Offset(40, 100));
      check(period / 2, const Offset(120, 180));
      check(period * .75, const Offset(200, 100));
      check(period, const Offset(120, 20));
      check(-period / 4, const Offset(200, 100));
    }
  });

  test('shared zodiac glyphs preserve order and request text presentation', () {
    expect(zodiacGlyphs.length, 12);
    expect(zodiacGlyphs.toSet().length, 12);
    expect(zodiacGlyphs.first, '♈');
    expect(zodiacGlyphs.last, '♓');
    expect(chartTextPresentation('♈'), '♈\uFE0E');
    expect(chartTextPresentation('ASC #433'), 'ASC #433');
    expect(chartTextPresentation('♂'), '♂\uFE0E');
  });

  test('dial anchors are invariant across two full periods', () {
    // Geometry hit testing is exercised by the chart acceptance suite;
    // cardinal wrap is independent of label placement.
    for (final p in dialPeriods) {
      final a = uranianDialPoint(Offset.zero, 50, 0, p);
      final b = uranianDialPoint(Offset.zero, 50, p * 2, p);
      expect((a - b).distance, lessThan(1e-9));
    }
  });

  test('glyph identity is independent of ordering and unknown factors', () {
    final names = ['Mars', 'Ay', 'Güneş', 'Güney Ay Düğümü', 'Ceres'];
    expect(names.map(chartGlyph).toList(), ['♂', '☽', '☉', '☋', 'Ceres']);
    expect(names.reversed.map(chartGlyph).toList(),
        ['Ceres', '☋', '☉', '☽', '♂']);
  });
}
