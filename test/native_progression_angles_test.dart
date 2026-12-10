import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-04C progressed axes and houses retain engine settings',(){
  final ep=Ephemeris();
  final birth=DateTime.utc(2000,1,1,12);
  final target=birth.add(const Duration(days:14610));
  for(final location in [(38.4,27.1),(51.48,0.0),(-33.87,151.2)]){
   for(final system in ['P','K','W','E']){
    for(final mean in [false,true]){
     final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:mean);
     final p=Predictive(ep,location.$1,location.$2,system,settings:settings);
     final epoch=birth.add(Duration(microseconds:(14610/365.2422*86400000000).round()));
     final actual=p.progressed(birth,target);
     final ref=settings.calculate(ep,epoch,location.$1,location.$2,system);
     expect(actual.settings.meanHouses,mean);
     expect(signed(actual.asc-ref.asc).abs(),lessThan(0.00001));
     expect(signed(actual.mc-ref.mc).abs(),lessThan(0.00001));
     expect(actual.houses.length,12);
     for(var i=0;i<12;i++){
      expect(signed(actual.houses[i]-ref.houses[i]).abs(),lessThan(0.00001));
      expect(actual.houses[i],inInclusiveRange(0,360));
      expect(signed(actual.houses[(i+6)%12]-actual.houses[i]).abs(),closeTo(180,0.00001));
     }
     if(system=='P'||system=='K'){
      expect(signed(actual.asc-actual.houses[0]).abs(),lessThan(0.00001));
      expect(signed(actual.mc-actual.houses[9]).abs(),lessThan(0.00001));
     }
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
