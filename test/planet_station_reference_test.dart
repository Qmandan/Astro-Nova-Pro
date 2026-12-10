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
    while(hi.difference(lo).inMilliseconds>1000){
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
     expect(results[a][i].difference(results[b][i]).inMilliseconds.abs(),lessThan(60000));
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');

 test('AUDIT-02F additional planetary station brackets',(){
  final engine=Ephemeris();
  final modes=[
   EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!),
   const EngineSettings(mode:EphemerisMode.moshier),
   EngineSettings(mode:EphemerisMode.jpl,path:env['ASTRO_JPL_PATH']!,jplFile:env['ASTRO_JPL_FILE']??'de440.eph'),
  ];
  final cases=[
   (3,DateTime.utc(2023,7,21),DateTime.utc(2023,7,24),true),
   (3,DateTime.utc(2023,9,2),DateTime.utc(2023,9,5),false),
   (4,DateTime.utc(2024,12,5),DateTime.utc(2024,12,9),true),
   (4,DateTime.utc(2025,2,22),DateTime.utc(2025,2,26),false),
   (5,DateTime.utc(2024,10,8),DateTime.utc(2024,10,11),true),
   (6,DateTime.utc(2024,6,28),DateTime.utc(2024,7,1),true),
   (7,DateTime.utc(2024,8,31),DateTime.utc(2024,9,3),true),
   (8,DateTime.utc(2024,7,1),DateTime.utc(2024,7,4),true),
   (9,DateTime.utc(2024,5,1),DateTime.utc(2024,5,4),true),
   (5,DateTime.utc(2025,2,3),DateTime.utc(2025,2,6),false),
   (6,DateTime.utc(2024,11,14),DateTime.utc(2024,11,17),false),
   (7,DateTime.utc(2025,1,29),DateTime.utc(2025,2,2),false),
   (8,DateTime.utc(2024,12,6),DateTime.utc(2024,12,9),false),
   (9,DateTime.utc(2024,10,10),DateTime.utc(2024,10,14),false),
  ];
  for(final (index,start,end,initialDirect) in cases){
   final results=<DateTime>[];
   for(final mode in modes){
    Planet p(DateTime t)=>mode.calculate(engine,t,0,0,'W').planets[index];
    var lo=start,hi=end;
    expect(p(lo).speed>0,initialDirect);
    expect(p(hi).speed>0,!initialDirect);
    while(hi.difference(lo).inMilliseconds>1000){
     final mid=lo.add(Duration(milliseconds:hi.difference(lo).inMilliseconds~/2));
     if((p(mid).speed>0)==initialDirect){lo=mid;}else{hi=mid;}
    }
    results.add(hi);
    print('AUDIT-02F ${p(hi).name} ${mode.mode.name} station=$hi');
   }
   for(var a=0;a<results.length;a++){
    for(var b=a+1;b<results.length;b++){
     expect(results[a].difference(results[b]).inMilliseconds.abs(),lessThan(60000));
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
