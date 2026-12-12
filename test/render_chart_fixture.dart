import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/chart_session.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/layered_chart_wheel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('synthetic wheel renders', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final loader = FontLoader('Roboto')..addFont(
      File(
        Platform.environment['CHART_FONT'] ??
            '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
    await loader.load();
    final date = DateTime.utc(2000, 1, 1, 12);
    final settings = EngineSettings(
      mode: EphemerisMode.swiss,
      path: Platform.environment['ASTRO_EPHE_PATH']!,
    );
    final request = ChartRequest(
      settings.calculate(Ephemeris(), date, 0, 0, 'P'),
      date,
      0,
      0,
      'P',
      'Fixture',
      {90: 7, 120: 7, 180: 8},
    );
    final scene = await loadScene(
      request,
      [Kind.natal, Kind.transit, Kind.secondaryProgression],
      Kind.natal,
      DateTime.utc(2025),
      false,
      false,
      () => true,
    );
    for (final d in dialPeriods) {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      canvas.drawColor(const Color(0xff101726), BlendMode.src);
      LayeredChartWheel(
        scene.data,
        period: d,
        pointer: scene.marks.first.longitude,
        interval: 22.5,
        orbs: request.orbs,
      ).paint(canvas, const Size.square(640));
      final pic = rec.endRecording();
      final img = await pic.toImage(640, 640);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      final output = Directory(
        Platform.environment['CHART_OUTPUT'] ?? 'build/audit19',
      )..createSync(recursive: true);
      await File(
        '${output.path}/wheel-$d.png',
      ).writeAsBytes(bytes!.buffer.asUint8List());
      img.dispose();
      pic.dispose();
    }
  });
}
