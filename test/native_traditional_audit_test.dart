import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/figuris.dart';
import '../lib/almuten.dart';
import '../lib/analysis.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-08 real syzygy and planetary hour matrix',(){
  final ep=Ephemeris();
  var count=0;
  for(final zodiac in [null,...Ayanamsa.values]){
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,ayanamsa:zodiac,meanHouses:true);
   for(final loc in [(38.4,27.1,180),(-33.86,151.2,600),(51.48,0.0,0)]){
    for(final birth in [DateTime.utc(1980,2,29,6,30),DateTime.utc(2025,6,21,0),DateTime.utc(2025,12,21,18)]){
     final chart=settings.calculate(ep,birth,loc.$1,loc.$2,'W');
     List<double> lights(DateTime t){
      final p=settings.calculate(ep,t,loc.$1,loc.$2,'W').planets;
      return [p[0].longitude,p[1].longitude];
     }
     final sy=prenatalSyzygy(birth,lights);
     final other=previousOtherSyzygy(sy,lights);
     expect(sy.utc.isAfter(birth),isFalse);
     expect(birth.difference(sy.utc).inHours,lessThan(17*24));
     expect(other.newMoon,isNot(sy.newMoon));
     expect(sy.utc.difference(other.utc).inHours,inInclusiveRange(12*24,17*24));
     for(final event in [sy,other]){
      double delta(DateTime t){final p=lights(t);return norm(p[1]-p[0]-(event.newMoon?0:180)+180)-180;}
      expect(delta(event.utc).abs(),lessThan(0.0003));
      expect(delta(event.utc.subtract(const Duration(seconds:2))),lessThan(0));
      expect(delta(event.utc.add(const Duration(seconds:2))),greaterThan(0));
     }
     for(final geometric in [true,false]){
      final h=calculatePlanetHour(birth,chart,loc.$1,loc.$2,geometric:geometric,offsetMinutes:loc.$3);
      expect(h.index,inInclusiveRange(1,24));
      expect(birth.isBefore(h.start),isFalse);
      expect(birth.isBefore(h.end),isTrue);
      expect(h.day,h.index<=12);
      expect(h.end.difference(h.start).inMinutes,inInclusiveRange(30,100));
      final scores=figurisScores(chart,sy,h,planetaryDayRuler(h),defaultFigurisWeights);
      expect(scores.length,7);
      expect(scores.values.every((v)=>v.length==9&&v.every((x)=>x>=0)),isTrue);
     }
     count++;
    }
   }
  }
  expect(count,54);
  print('AUDIT-08 native charts=$count');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
