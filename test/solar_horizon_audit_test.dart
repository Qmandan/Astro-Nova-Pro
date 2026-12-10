import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';
import '../lib/analysis.dart';

void main(){
 final env=Platform.environment;
 test('Solar horizon and lots independent of house system and zodiac',(){
  final e=Ephemeris();
  final swiss=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  final jpl=EngineSettings(mode:EphemerisMode.jpl,path:env['ASTRO_JPL_PATH']!,jplFile:'de440.eph');
  final engines=[swiss,const EngineSettings(),jpl];
  var charts=0,oldMismatches=0;
  for(final hour in [0,5,6,7,12,17,18,19]){
   final date=DateTime.utc(2024,3,20,hour);
   final ref=swiss.calculate(e,date,0,0,'P');
   if(hour==0||hour==5||hour==19)expect(ref.isDay,false);
   if(hour==7||hour==12||hour==17)expect(ref.isDay,true);
   for(final base in engines){
    for(final zodiac in <Ayanamsa?>[null,...Ayanamsa.values]){
     final s=EngineSettings(mode:base.mode,path:base.path,jplFile:base.jplFile,ayanamsa:zodiac);
     for(final system in supportedHouseSystems.keys){
      final c=s.calculate(e,date,0,0,system);
      expect(c.solarAltitude,isNotNull);
      expect(c.solarAltitude!,closeTo(ref.solarAltitude!,0.01));
      expect(c.isDay,ref.isDay);
      final sun=c.planets.first.longitude,moon=c.planets[1].longitude;
      if((houseOf(sun,c.houses)>=7)!=c.isDay)oldMismatches++;
      final lots=arabicLots(c,day:c.isDay!);
      final offset=c.isDay!?moon-sun:sun-moon;
      expect(lots['Şans Noktası'],closeTo((c.asc+offset)%360,1e-9));
      expect(lots['Ruh Noktası'],closeTo((c.asc-offset)%360,1e-9));
      charts++;
     }
    }
   }
  }
  expect(charts,2448);
  expect(oldMismatches,greaterThan(0));
  for(final s in engines){
   for(final lat in [80.0,-80.0]){
    for(final month in [6,12]){
     for(final hour in [0,12]){
      final c=s.calculate(e,DateTime.utc(2024,month,21,hour),lat,0,'W');
      expect(c.isDay,(lat>0)==(month==6));
      charts++;
     }
    }
   }
  }
  var crossings=0;
  for(final base in engines){
   for(final rising in [true,false]){
    final start=DateTime.utc(2024,3,20,rising?5:17);
    var lo=start.millisecondsSinceEpoch,hi=lo+7200000;
    ChartData at(int ms)=>base.calculate(e,DateTime.fromMillisecondsSinceEpoch(ms,isUtc:true),0,0,'W');
    expect(at(lo).isDay,!rising);
    expect(at(hi).isDay,rising);
    while(hi-lo>1000){
     final mid=(lo+hi)~/2;
     if(at(mid).isDay==rising){hi=mid;}else{lo=mid;}
    }
    expect(at(lo).isDay,!rising);
    expect(at(hi).isDay,rising);
    expect(at(lo).solarAltitude!.abs(),lessThan(0.01));
    expect(at(hi).solarAltitude!.abs(),lessThan(0.01));
    final before=at(lo-60000),after=at(hi+60000);
    expect(before.isDay,!rising);
    expect(after.isDay,rising);
    crossings++;
   }
  }
  expect(crossings,6);
  stdout.writeln('AUDIT-02H horizon crossings=$crossings bracket_ms<=1000');
  stdout.writeln('AUDIT-02H horizon charts=$charts old_house_mismatches=$oldMismatches');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
