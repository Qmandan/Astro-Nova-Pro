import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double delta(double a,num b)=>((a-b+180)%360-180).abs();
void main(){
 final env=Platform.environment;
 test('80 sidereal reference charts and tropical isolation',(){
  final rows=jsonDecode(File(env['ASTRO_SIDEREAL_REFERENCE']!).readAsStringSync()) as List;
  expect(rows.length,80);
  final e=Ephemeris();
  final path=env['ASTRO_EPHE_PATH']!;
  final tropical=EngineSettings(mode:EphemerisMode.swiss,path:path);
  for(final r in rows){
   final date=DateTime.utc(r['year'] as int,1,1,12);
   final system=r['system'] as String;
   final before=tropical.calculate(e,date,38.46,27.1,system);
   final mode=Ayanamsa.values.firstWhere((a)=>a.nativeId==r['mode']);
   final c=EngineSettings(mode:EphemerisMode.swiss,path:path,ayanamsa:mode).calculate(e,date,38.46,27.1,system);
   expect(c.settings.ayanamsa,mode);
   expect(c.planets.length,11);
   for(var i=0;i<11;i++){
    final p=c.planets[i], v=r['planets'][i] as List;
    expect(delta(p.longitude,v[0] as num),lessThan(0.0001));
    expect(p.latitude,closeTo(v[1] as num,0.0001));
    expect(p.speed,closeTo(v[2] as num,0.0001));
   }
   for(var i=0;i<12;i++){
    expect(delta(c.houses[i],r['houses'][i] as num),lessThan(0.0001));
   }
   expect(delta(c.asc,r['asc'] as num),lessThan(0.0001));
   expect(delta(c.mc,r['mc'] as num),lessThan(0.0001));
   final after=tropical.calculate(e,date,38.46,27.1,system);
   expect(after.houses,before.houses);
   expect(after.asc,before.asc);
   expect(after.mc,before.mc);
   for(var i=0;i<11;i++){
    expect(delta(after.planets[i].longitude,before.planets[i].longitude),lessThan(0.0000001));
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1'||env['ASTRO_SIDEREAL_REFERENCE']==null);
}
