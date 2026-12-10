import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-05 solar arc preserves natal geometry and applies progressed solar displacement',(){
  final ep=Ephemeris();
  var count=0;
  double distance(double a,double b)=>math.acos(math.cos((a-b)*math.pi/180))*180/math.pi;
  for(final birth in [DateTime.utc(1980,2,29,6,30),DateTime.utc(2000,3,19,12),DateTime.utc(2025,12,31,23)]){
   for(final zodiac in [null,...Ayanamsa.values]){
    for(final system in ['P','W']){
     final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,ayanamsa:zodiac,meanHouses:true);
     final p=Predictive(ep,38.4,27.1,system,settings:settings);
     final n=p.at(birth);
     for(final age in [0,1,25,60,100]){
      final target=birth.add(Duration(milliseconds:(age*365.2422*86400000).round()));
      final solar=p.at(birth.add(Duration(days:age))).planets.first.longitude;
      final arc=signed(solar-n.planets.first.longitude);
      final actual=p.solarArc(birth,target);
      expect(actual.settings.ayanamsa,zodiac);
      expect(actual.settings.meanHouses,isTrue);
      expect(signed(actual.planets.first.longitude-solar).abs(),lessThan(0.000001));
      for(var i=0;i<n.planets.length;i++){
       expect(actual.planets[i].name,n.planets[i].name);
       expect(signed(actual.planets[i].longitude-n.planets[i].longitude-arc).abs(),lessThan(0.000001));
       expect(actual.planets[i].longitude,inInclusiveRange(0,360));
       for(var j=0;j<i;j++){
        expect(distance(actual.planets[i].longitude,actual.planets[j].longitude),closeTo(distance(n.planets[i].longitude,n.planets[j].longitude),0.000001));
       }
      }
      for(var i=0;i<12;i++){
       expect(signed(actual.houses[i]-n.houses[i]-arc).abs(),lessThan(0.000001));
      }
      expect(signed(actual.asc-n.asc-arc).abs(),lessThan(0.000001));
      expect(signed(actual.mc-n.mc-arc).abs(),lessThan(0.000001));
      count++;
     }
    }
   }
  }
  print('AUDIT-05 charts=$count');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
