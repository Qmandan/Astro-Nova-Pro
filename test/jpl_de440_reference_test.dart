import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double angularDifference(double a,double b)=>((a-b+180)%360-180).abs();

void main(){
 final env=Platform.environment;
 final path=env['ASTRO_JPL_PATH'];
 final filename=env['ASTRO_JPL_FILE']??'de440.eph';
 test('Selected JPL file calculates planetary positions near Swiss reference',(){
  final engine=Ephemeris();
  final jpl=EngineSettings(mode:EphemerisMode.jpl,path:path!,jplFile:filename);
  final swiss=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final year in [1900,1950,2000,2025,2050]){
   final date=DateTime.utc(year,1,1,12);
   final a=jpl.calculate(engine,date,0,0,'W');
   final b=swiss.calculate(engine,date,0,0,'W');
   expect(a.planets.length,11);
   for(var i=0;i<10;i++){
    final p=a.planets[i],q=b.planets[i];
    expect(p.name,q.name);
    expect(angularDifference(p.longitude,q.longitude),lessThan(0.01),reason:'$year ${p.name} longitude');
    expect((p.latitude!-q.latitude!).abs(),lessThan(0.01),reason:'$year ${p.name} latitude');
    expect((p.speed-q.speed).abs(),lessThan(0.01),reason:'$year ${p.name} speed');
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1'||path==null);
}
