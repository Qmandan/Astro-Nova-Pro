import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-06 solar and lunar returns across zodiac modes',(){
  final ep=Ephemeris();
  var count=0;
  for(final zodiac in [null,...Ayanamsa.values]){
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,ayanamsa:zodiac,meanHouses:true);
   final p=Predictive(ep,38.4,27.1,'P',settings:settings);
   for(final birth in [DateTime.utc(1980,2,29,6,30),DateTime.utc(2000,3,20,12)]){
    final natal=p.at(birth);
    for(final body in [0,1]){
     expect(p.nextReturn(birth,birth,body),birth);
     final start=DateTime.utc(2025,1,1);
     final goal=natal.planets[body].longitude;
     double delta(DateTime t)=>signed(p.at(t).planets[body].longitude-goal);
     final hit=p.nextReturn(birth,start,body);
     expect(hit.isBefore(start),isFalse);
     expect(hit.difference(start).inSeconds,lessThan((body==0?370:30)*86400));
     expect(delta(hit).abs(),lessThan(0.00003));
     expect(delta(hit.subtract(const Duration(seconds:1))),lessThan(0));
     expect(delta(hit.add(const Duration(seconds:1))),greaterThan(0));
     // Independently bracket the first crossing using a six-hour grid.
     var a=start;
     final step=const Duration(hours:6);
     while(a.isBefore(hit)){
      final b=a.add(step);
      final x=delta(a),y=delta(b);
      if(x<=0&&y>=0&&y-x<180){
       expect(hit.isBefore(a),isFalse);
       expect(hit.isAfter(b.add(const Duration(milliseconds:100))),isFalse);
       break;
      }
      a=b;
     }
     final chart=p.at(hit);
     expect(chart.settings.ayanamsa,zodiac);
     expect(chart.settings.meanHouses,isTrue);
     final next=p.nextReturn(birth,hit.add(const Duration(seconds:2)),body);
     final days=next.difference(hit).inSeconds/86400;
     expect(days,inInclusiveRange(body==0?364:25,body==0?367:30));
     count+=2;
    }
   }
  }
  print('AUDIT-06 returns=$count');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
