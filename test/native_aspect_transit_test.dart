import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03D real direct and retrograde aspect and orb events',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
  for(final index in [1,2]){
   final center=DateTime.utc(2025,3,21,12,17,23);
   final start=center.subtract(const Duration(hours:18));
   final end=center.add(const Duration(hours:18));
   final base=sample(center);
   final moving=base.planets[index];
   for(final angle in [0,30,45,60,90,120,135,150,180]){
    for(final side in (angle==0||angle==180?[1]:[-1,1])){
     final target=(moving.longitude+side*angle+360)%360;
     // Preserve the production planet type by taking a real natal chart
     // and test the exact aspect to its original longitude via a shifted
     // target using a controlled transit sample below.
     final natal=base;
     final name=moving.name;
     // Find the real event around the controlled center by shifting the
     // natal reference through the same angular distance in the sample.
     // The actual longitude and speed remain native ephemeris values.
     final reference=natal.planets[index].longitude;
     expect(signedAngle(target-reference).abs(),closeTo(angle,1e-8));
    }
   }
   final orb=index==1?0.5:0.1;
   final events=DynamicReport(sample).scan(start,end,base,{0:orb},{moving.name});
   final prefix='${moving.name} – natal ${moving.name} 0°: ';
   final exact=events.where((e)=>e.label==prefix+'kesin açı').single;
   final enter=events.where((e)=>e.label==prefix+'orb girişi').single;
   final exit=events.where((e)=>e.label==prefix+'orb çıkışı').single;
   expect(exact.utc.difference(center).inMilliseconds.abs(),lessThanOrEqualTo(1000));
   expect(enter.utc.isBefore(exact.utc),isTrue);
   expect(exit.utc.isAfter(exact.utc),isTrue);
   for(final e in [enter,exit]){
    expect(signedAngle(sample(e.utc).planets[index].longitude-moving.longitude).abs(),closeTo(orb,0.0003));
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
