import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03E real Mercury close crossings near station',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
  var lo=DateTime.utc(2025,3,14),hi=lo.add(const Duration(days:3));
  double speed(DateTime t)=>sample(t).planets[2].speed;
  expect(speed(lo),greaterThan(0));
  expect(speed(hi),lessThan(0));
  while(hi.difference(lo).inMilliseconds>1000){
   final mid=lo.add(Duration(milliseconds:hi.difference(lo).inMilliseconds~/2));
   if(speed(mid)>0){lo=mid;}else{hi=mid;}
  }
  final station=hi;
  final start=station.subtract(const Duration(minutes:90));
  final end=start.add(const Duration(hours:3));
  final base=sample(station);
  final p=base.planets[2];
  final left=signedAngle(sample(start).planets[2].longitude-p.longitude);
  final right=signedAngle(sample(end).planets[2].longitude-p.longitude);
  expect(left,lessThan(0));expect(right,lessThan(0));
  final target=(p.longitude+(left>right?left:right)/2+360)%360;
  final natal=ChartData([Planet('Ref',target,0)],base.houses,base.asc,base.mc,settings:settings);
  final events=DynamicReport(sample).scan(start,end,natal,{0:0},{p.name});
  final exact=events.where((e)=>e.label.endsWith('kesin açı')).toList();
  expect(exact.length,2);
  expect(exact.first.utc.isBefore(station),isTrue);
  expect(exact.last.utc.isAfter(station),isTrue);
  double d(DateTime t)=>signedAngle(sample(t).planets[2].longitude-target);
  expect(d(exact.first.utc.subtract(const Duration(seconds:3))),lessThan(0));
  expect(d(exact.first.utc.add(const Duration(seconds:3))),greaterThan(0));
  expect(d(exact.last.utc.subtract(const Duration(seconds:3))),greaterThan(0));
  expect(d(exact.last.utc.add(const Duration(seconds:3))),lessThan(0));
  print('AUDIT-03E station=$station paired=${exact.first.utc}, ${exact.last.utc}');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
