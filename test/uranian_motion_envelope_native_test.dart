import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_layers.dart';
import '../lib/uranian_layer_catalog.dart';
import '../lib/uranian_native_speed.dart';
import '../lib/hamburg.dart';

void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Measure sampled speed and acceleration envelopes across native factors',(){
  final birth=DateTime.utc(1980,1,1,12);
  final start=DateTime.utc(2024,1,1);
  final layers={UranianLayer.natal,UranianLayer.transit,UranianLayer.progressed,UranianLayer.solarArc};
  for(final mode in LunarNodeMode.values){
   for(final lat in [0.0,38.42,-33.86,60.0]){
    final engine=Predictive(Ephemeris(),lat,27.14,'P',settings:EngineSettings(nodeMode:mode));
    final ids=[
     ...calculateUranianLayers(engine,birth,start,layers),
     ...calculateUranianCatalogLayers(engine,birth,start,layers,path!,hamburg:hamburgNames.toSet(),asteroids:{1,2,3,4})
    ].map((f)=>f.id).toList();
    final maxima=<String,double>{};
    final acceleration=<String,double>{};
    final reversals=<String,int>{};
    Map<String,double>? previous;
    for(var i=0;i<=720;i++){
     final t=start.add(Duration(hours:i));
     final current=nativeUranianSpeeds(engine,birth,t,ids,path!);
     for(final id in ids){
      final key=id.key;
      final v=current[key]!;
      expect(v.isFinite,isTrue);
      maxima[key]=math.max(maxima[key]??0.0,v.abs());
      if(previous!=null){
       final p=previous[key]!;
       acceleration[key]=math.max(acceleration[key]??0.0,(v-p).abs()*24);
       if(v*p<0)reversals[key]=(reversals[key]??0)+1;
      }
     }
     previous=current;
    }
    for(final id in ids){
     final key=id.key;
     print('MOTION_SAMPLE mode=$mode lat=$lat id=$key speed=${maxima[key]} acceleration=${acceleration[key]} reversals=${reversals[key]??0}');
     if(id.layer==UranianLayer.natal)expect(maxima[key],0);
    }
   }
  }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:10)));
}
