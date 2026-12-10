import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03C lunar crossings of all natal house boundaries',(){
  final ep=Ephemeris();
  for(final mean in [false,true]){
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:mean);
   ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
   final natal=sample(DateTime.utc(2000,1,1,12));
   final start=DateTime.utc(2025,3,1),end=start.add(const Duration(days:30));
   final name=natal.planets[1].name;
   final events=DynamicReport(sample).scan(start,end,natal,{}, {name});
   for(var k=0;k<12;k++){
    final target=natal.houses[k];
    final hits=events.where((e)=>e.label=='$name: natal ev ${k+1} sınırı').toList();
    expect(hits,isNotEmpty);
    double distance(DateTime t)=>signedAngle(sample(t).planets[1].longitude-target);
    var expected=0;
    for(var a=start;a.isBefore(end);a=a.add(const Duration(hours:1))){
     final b=a.add(const Duration(hours:1));
     final x=distance(a),y=distance(b);
     if(x<=0&&y>0&&(x-y).abs()<180)expected++;
    }
    expect(hits.length,expected);
    for(final hit in hits){
     expect(distance(hit.utc.subtract(const Duration(seconds:2))),lessThan(0));
     expect(distance(hit.utc.add(const Duration(seconds:2))),greaterThan(0));
    }
   }
   expect(events.where((e)=>e.label=='$name: burç sınırı 0°'),isNotEmpty);
   print('AUDIT-03C mean=$mean lunar house events=${events.where((e)=>e.label.contains("natal ev")).length}');
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
 test('AUDIT-03C retrograde Mercury returns across natal ascendant',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
  final start=DateTime.utc(2025,3,20),end=start.add(const Duration(days:2));
  final targetTime=start.add(const Duration(hours:17,minutes:23));
  final base=sample(start);
  final target=sample(targetTime).planets[2].longitude;
  final natal=ChartData(base.planets,List.generate(12,(i)=>(target+i*30)%360),target,(target+270)%360,settings:settings);
  final name=base.planets[2].name;
  final hit=DynamicReport(sample).scan(start,end,natal,{}, {name}).where((e)=>e.label=='$name: natal ev 1 sınırı').single;
  expect(hit.utc.difference(targetTime).inMilliseconds.abs(),lessThanOrEqualTo(1000));
  expect(signedAngle(sample(hit.utc.subtract(const Duration(seconds:2))).planets[2].longitude-target),greaterThan(0));
  expect(signedAngle(sample(hit.utc.add(const Duration(seconds:2))).planets[2].longitude-target),lessThan(0));
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
