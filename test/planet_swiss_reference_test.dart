import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final env=Platform.environment;
 test('Swiss file planetary coordinates match Python reference',(){
  final rows=jsonDecode(File(env['ASTRO_PLANET_REFERENCE']!).readAsStringSync()) as List;
  expect(rows.length,5);
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final row in rows){
   final c=settings.calculate(engine,DateTime.utc(row['year'] as int,1,1,12),0,0,'W');
   final points=row['points'] as List;
   expect(points.length,10);
   for(var i=0;i<10;i++){
    final p=c.planets[i],ref=points[i] as List;
    expect(p.longitude,closeTo(ref[0] as num,0.0001));
    expect(p.latitude,closeTo(ref[1] as num,0.0001));
    expect(p.speed,closeTo(ref[2] as num,0.0001));
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
