import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final env=Platform.environment;
 final path=env['ASTRO_JPL_PATH'];
 test('DE440 interior dates calculate and exterior dates reject',(){
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.jpl,path:path!,jplFile:'de440.eph');
  for(final date in [DateTime.utc(1550,7,1),DateTime.utc(2650,1,1)]){
   final chart=settings.calculate(engine,date,0,0,'W');
   expect(chart.planets.length,11);
   expect(chart.planets.every((p)=>p.longitude.isFinite&&p.speed.isFinite&&p.latitude!.isFinite),isTrue);
  }
  for(final date in [DateTime.utc(1549,1,1),DateTime.utc(2651,1,1)]){
   expect(()=>settings.calculate(engine,date,0,0,'W'),throwsStateError,reason:date.toIso8601String());
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1'||path==null);
}
