import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final env=Platform.environment;
 test('Swiss calculations remain available across internal 600-year file transitions',(){
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final year in [600,1200,1800,2400,3000,3600,4200,4800]){
   final boundary=DateTime.utc(year,1,1,12);
   for(final date in [boundary.subtract(const Duration(days:2)),boundary,boundary.add(const Duration(days:2))]){
    final chart=settings.calculate(engine,date,0,0,'W');
    expect(chart.planets.length,11,reason:date.toIso8601String());
    for(final p in chart.planets){
     expect(p.longitude.isFinite,isTrue);
     expect(p.longitude,inInclusiveRange(0,360));
     expect(p.speed.isFinite,isTrue);
     expect(p.latitude?.isFinite,isTrue);
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
