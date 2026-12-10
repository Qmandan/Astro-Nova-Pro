import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/catalog.dart';
import '../lib/catalog_engine.dart';
import '../lib/asteroid_transits.dart';

void main(){
 final env=Platform.environment;
 test('Real minor body returns preserve natal zodiac',(){
  final path=env['ASTRO_EPHE_PATH']!;
  final engine=Ephemeris();
  final epoch=DateTime.utc(2025,7,1,12);
  final entries=[for(final n in [1,2,3,4,2060,5145])asteroid(n)];
  var checks=0;
  for(final a in <Ayanamsa?>[null,...Ayanamsa.values]){
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:path,ayanamsa:a);
   final natal=settings.calculate(engine,epoch,38.46,27.1,'W');
   final report=calculateCatalog(epoch,path,entries,ayanamsa:a);
   expect(report.errors,isEmpty);
   final events=catalogTransits(epoch.subtract(const Duration(hours:6)),epoch.add(const Duration(hours:6)),path,natal,report,38.46,27.1,'W');
   final returns=events.where((e)=>e.isReturn).toList();
   expect(returns.length,entries.length,reason:'$a');
   expect(returns.map((e)=>e.moving).toSet(),entries.map((e)=>e.key).toSet());
   for(final event in returns){
    expect(event.utc.difference(epoch).inMilliseconds.abs(),lessThanOrEqualTo(1000),reason:'$a ${event.moving}');
    checks++;
   }
  }
  expect(checks,36);
  print('AUDIT-02H catalog zodiac return checks=$checks');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
