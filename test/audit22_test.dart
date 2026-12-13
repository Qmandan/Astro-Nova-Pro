import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astro_nova_pro/main.dart';
import 'package:astro_nova_pro/navigation.dart';
import 'package:astro_nova_pro/reports.dart';
import 'package:astro_nova_pro/ephemeris.dart';

void main() {
  for (final size in [const Size(320, 600), const Size(640, 320)]) {
    testWidgets('menu, settings and profile navigation $size', (t) async {
      SharedPreferences.setMockInitialValues({'engine': 'moshier'});
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(const AstroApp());
      await t.pumpAndSettle();
      expect(find.byType(ModuleMenu), findsOneWidget);
      expect(find.text('Geliştirilecek'), findsNWidgets(4));
      await t.tap(find.text('Profiller'));
      await t.pumpAndSettle();
      expect(find.text('Kişi Profilleri'), findsOneWidget);
      await t.tap(find.byTooltip('Ayarlar'));
      await t.pumpAndSettle();
      expect(find.text('Ayarlar'), findsOneWidget);
      await t.tap(find.text('Haritalar'));
      await t.pumpAndSettle();
      expect(find.text('Profil bilgilerini gir'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('saved report freezes epoch and settings', (t) async {
    SharedPreferences.setMockInitialValues({});
    final orbs = {90: 3.0};
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReportContext(
            profile: 'T',
            birth: DateTime.utc(2000),
            system: 'W',
            settings: const EngineSettings(ayanamsa: Ayanamsa.lahiri),
            orbs: orbs,
            child: ReportButton('Test', () => 'sample'),
          ),
        ),
      ),
    );
    await t.tap(find.text('Raporu aç'));
    await t.pumpAndSettle();
    orbs[90] = 7;
    await t.tap(find.text('Kaydet'));
    await t.pumpAndSettle();
    final p = await SharedPreferences.getInstance();
    final saved = p.getString(p.getKeys().single)!;
    expect(saved, contains('lahiri'));
    expect(saved, contains('90: 3.0'));
    expect(saved, contains('2000-01-01'));
  });
}
