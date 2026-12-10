import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-04A/B progression epoch and native chart propagation',(){
  final ep=Ephemeris();
  final birth=DateTime.utc(1980,2,29,6,30);
  for(final zodiac in [null,...Ayanamsa.values]){
   for(final node in LunarNodeMode.values){
    final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,ayanamsa:zodiac,nodeMode:node,meanHouses:true);
    final p=Predictive(ep,38.4,27.1,'P',settings:settings);
    expect(p.progressedTime(birth,birth),birth);
    for(final years in [0.5,1.0,20.25,45.0,100.0]){
     final target=birth.add(Duration(milliseconds:(years*365.2422*86400000).round()));
     final expected=birth.add(Duration(milliseconds:(years*86400000).round()));
     final epoch=p.progressedTime(birth,target);
     expect(epoch.difference(expected).inMicroseconds.abs(),lessThanOrEqualTo(10));
     final actual=p.progressed(birth,target);
     final reference=settings.calculate(ep,expected,38.4,27.1,'P');
     expect(actual.settings.ayanamsa,zodiac);
     expect(actual.settings.nodeMode,node);
     expect(actual.settings.meanHouses,isTrue);
     for(var i=0;i<reference.planets.length;i++){
      expect(signed(actual.planets[i].longitude-reference.planets[i].longitude).abs(),lessThan(0.000001));
      expect(actual.planets[i].speed,closeTo(reference.planets[i].speed,0.000001));
     }
     for(var i=0;i<12;i++){
      expect(signed(actual.houses[i]-reference.houses[i]).abs(),lessThan(0.00001));
     }
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
