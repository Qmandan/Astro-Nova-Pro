import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/chart_style.dart';

void main() {
  test('chart style presets have readable text contrast', () {
    for (final style in [ChartStyle.dark, ChartStyle.light]) {
      final a = style.text.computeLuminance();
      final b = style.background.computeLuminance();
      final ratio = a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
      expect(ratio, greaterThanOrEqualTo(4.5));
    }
  });
}
