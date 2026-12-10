import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double delta(double a,double b)=>((a-b+180)%360-180).abs();
void main(){
 final env=Platform.environment;
 test('5100 natal house reference charts',(){
  expect(env['ASTRO_HOUSE_REFERENCE'],isNotNull);
  final rows=jsonDecode(File(env['ASTRO_HOUSE_REFERENCE']!).readAsStringSync()) as List;
  expect(rows.length,5100);
  var checks=0;
  var maxDelta=0.0;
  void check(double actual,double expected,String reason){
   final d=delta(actual,expected);
   if(d>maxDelta)maxDelta=d;
   expect(d,lessThan(0.0001),reason:reason);
   checks++;
  }
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final r in rows){
   final chart=settings.calculate(engine,DateTime.utc(r['year'] as int,(r['month'] as int?)??1,(r['day'] as int?)??1,(r['hour'] as int?)??12,(r['minute'] as int?)??0,(r['second'] as int?)??0),(r['lat'] as num).toDouble(),(r['lon'] as num).toDouble(),r['system'] as String);
   expect(chart.houses.length,12);
   for(var i=0;i<12;i++){
    check(chart.houses[i],(r['houses'][i] as num).toDouble(),'$r cusp $i');
   }
   check(chart.asc,(r['asc'] as num).toDouble(),'$r ASC');
   check(chart.mc,(r['mc'] as num).toDouble(),'$r MC');
   expect(chart.vertex,isNotNull);
   final vertex=(r['vertex'] as num).toDouble();
   check(chart.vertex!,vertex,'$r Vertex');
   check(chart.antiVertex!,(vertex+180)%360,'$r Anti-Vertex');
  }
  expect(checks,81600);
  stdout.writeln('AUDIT-02C charts=${rows.length} checks=$checks max_arcsec=${maxDelta*3600}');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
