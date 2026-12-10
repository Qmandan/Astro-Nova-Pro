import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03D complete: 32 directed aspect cases and 96 events',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
  final center=DateTime.utc(2025,3,21,12,17,23);
  final start=center.subtract(const Duration(hours:18)),end=center.add(const Duration(hours:18));
  final base=sample(center);
  for(final index in [1,2]){
   final p=base.planets[index];
   expect(p.speed>0,index==1);
   final orb=index==1?0.5:0.1;
   for(final angle in [0,30,45,60,90,120,135,150,180]){
    for(final side in (angle==0||angle==180?[1]:[-1,1])){
     final target=(p.longitude+side*angle+360)%360;
     final natal=ChartData([Planet('Referans',target,0)],base.houses,base.asc,base.mc,settings:settings);
     final events=DynamicReport(sample).scan(start,end,natal,{angle:orb},{p.name});
     final prefix='${p.name} – natal Referans $angle°: ';
     final exact=events.where((e)=>e.label==prefix+'kesin açı').single;
     final enter=events.where((e)=>e.label==prefix+'orb girişi').single;
     final exit=events.where((e)=>e.label==prefix+'orb çıkışı').single;
     expect(exact.utc.difference(center).inMilliseconds.abs(),lessThanOrEqualTo(1000));
     expect(enter.utc.isBefore(exact.utc),isTrue);
     expect(exit.utc.isAfter(exact.utc),isTrue);
     double error(DateTime t)=>(signedAngle(sample(t).planets[index].longitude-target).abs()-angle).abs();
     for(final e in [enter,exit]){
      expect(error(e.utc),closeTo(orb,0.0003));
     }
     expect(error(enter.utc.subtract(const Duration(seconds:2))),greaterThan(orb));
     expect(error(enter.utc.add(const Duration(seconds:2))),lessThan(orb));
     expect(error(exit.utc.subtract(const Duration(seconds:2))),lessThan(orb));
     expect(error(exit.utc.add(const Duration(seconds:2))),greaterThan(orb));
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
