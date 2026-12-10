import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double delta(double a,double b)=>((a-b+180)%360-180).abs();
void main(){
 final env=Platform.environment;
 test('340 natal house reference charts',(){
  final rows=jsonDecode(File(env['ASTRO_HOUSE_REFERENCE']!).readAsStringSync()) as List;
  expect(rows.length,340);
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final r in rows){
   final chart=settings.calculate(engine,DateTime.utc(r['year'] as int,1,1,12),(r['lat'] as num).toDouble(),(r['lon'] as num).toDouble(),r['system'] as String);
   expect(chart.houses.length,12);
   for(var i=0;i<12;i++){
    expect(delta(chart.houses[i],(r['houses'][i] as num).toDouble()),lessThan(0.0001),reason:'$r cusp $i');
   }
   expect(delta(chart.asc,(r['asc'] as num).toDouble()),lessThan(0.0001));
   expect(delta(chart.mc,(r['mc'] as num).toDouble()),lessThan(0.0001));
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1'||env['ASTRO_HOUSE_REFERENCE']==null);
}
