import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-02F Mercury April 2024 stations',(){
  final engine=Ephemeris();
  final modes=[
   EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!),
   const EngineSettings(mode:EphemerisMode.moshier),
   EngineSettings(mode:EphemerisMode.jpl,path:env['ASTRO_JPL_PATH']!,jplFile:env['ASTRO_JPL_FILE']??'de440.eph'),
  ];
  final results=<List<DateTime>>[];
  for(final mode in modes){
   Planet mercury(DateTime t)=>mode.calculate(engine,t,0,0,'W').planets[2];
   DateTime station(DateTime lo,DateTime hi,bool initialDirect){
    expect(mercury(lo).speed>0,initialDirect);
    expect(mercury(hi).speed>0,!initialDirect);
    while(hi.difference(lo).inSeconds>1){
     final mid=lo.add(Duration(milliseconds:hi.difference(lo).inMilliseconds~/2));
     if((mercury(mid).speed>0)==initialDirect){lo=mid;}else{hi=mid;}
    }
    expect(mercury(lo).speed*mercury(hi).speed,lessThanOrEqualTo(0));
    return hi;
   }
   final retro=station(DateTime.utc(2024,4,1),DateTime.utc(2024,4,3),true);
   final direct=station(DateTime.utc(2024,4,25),DateTime.utc(2024,4,27),false);
   expect(mercury(DateTime.utc(2024,4,12)).speed,lessThan(0));
   expect(mercury(DateTime.utc(2024,4,30)).speed,greaterThan(0));
   results.add([retro,direct]);
   print('AUDIT-02F ${mode.mode.name} retro=$retro direct=$direct');
  }
  for(var a=0;a<results.length;a++){
   for(var b=a+1;b<results.length;b++){
    for(var i=0;i<2;i++){
     expect(results[a][i].difference(results[b][i]).inSeconds.abs(),lessThan(600));
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
