import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03 real solar Aries ingress and natal conjunction',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38+25/60,27+8/60,'P');
  final start=DateTime.utc(2025,3,19),end=DateTime.utc(2025,3,22);
  final natal=sample(DateTime.utc(2000,1,1,12));
  final name=natal.planets.first.name;
  final events=DynamicReport(sample).scan(start,end,natal,{0:1.0},{name});
  final ingress=events.where((e)=>e.label=='$name: burç sınırı 0°').single;
  expect(ingress.utc.difference(DateTime.utc(2025,3,20,9,1)).inSeconds.abs(),lessThan(120));
  double angle(DateTime t)=>signedAngle(sample(t).planets.first.longitude);
  expect(angle(ingress.utc.subtract(const Duration(seconds:2))),lessThan(0));
  expect(angle(ingress.utc.add(const Duration(seconds:2))),greaterThan(0));
  final targetTime=DateTime.utc(2025,3,20,15,17,23);
  final target=sample(targetTime);
  final conjunction=DynamicReport(sample).scan(start,end,target,{0:1.0},{name}).where((e)=>e.label=='$name – natal $name 0°: kesin açı').single;
  expect(conjunction.utc.difference(targetTime).inMilliseconds.abs(),lessThanOrEqualTo(1000));
  final all=DynamicReport(sample).scan(start,end,target,{0:1.0},{name});
  final enter=all.where((e)=>e.label=='$name – natal $name 0°: orb girişi').single;
  final exit=all.where((e)=>e.label=='$name – natal $name 0°: orb çıkışı').single;
  expect(enter.utc.isBefore(conjunction.utc),isTrue);
  expect(exit.utc.isAfter(conjunction.utc),isTrue);
  for(final e in [enter,exit]){
   expect(signedAngle(sample(e.utc).planets.first.longitude-target.planets.first.longitude).abs(),closeTo(1,0.00003));
  }
  print('AUDIT-03 ingress=${ingress.utc} conjunction=${conjunction.utc} orbEnter=${enter.utc} orbExit=${exit.utc}');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
