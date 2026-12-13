import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:astro_nova_pro/chart_style.dart';

void main() {
  test('light chart default factor colors contrast against labels', () {
    for (final color in [const Color(0xff805b16), const Color(0xff235b99), const Color(0xff216b43)]) {
      expect(1.05 / (color.computeLuminance() + .05), greaterThanOrEqualTo(4.5));
    }
  });
  test('chart style presets have readable text contrast', () {
    for (final style in [ChartStyle.dark, ChartStyle.light]) {
      final a = style.text.computeLuminance();
      final b = style.background.computeLuminance();
      final ratio = a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
      expect(ratio, greaterThanOrEqualTo(4.5));
    }
  });
}
