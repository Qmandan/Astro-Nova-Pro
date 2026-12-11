import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_native_speed.dart';

void main(){
 test('Node speed convergence across calendar baselines',(){
  final birth=DateTime.utc(1980,1,1,12);
  final path=Platform.environment['ASTRO_EPHE_PATH']!;
  for(final mode in LunarNodeMode.values){
   final engine=Predictive(Ephemeris(),38.42,27.14,'P',settings:EngineSettings(nodeMode:mode));
   for(final target in [DateTime.utc(2000,6,15,8),DateTime.utc(2024,4,10,12),DateTime.utc(2025,1,1)]){
    for(final layer in [UranianLayer.transit,UranianLayer.progressed,UranianLayer.solarArc]){
     final id=UranianFactorId(layer,UranianFactorKind.planet,'Kuzey Ay Düğümü');
     final speed=nativeUranianSpeeds(engine,birth,target,[id],path)[id.key]!;
     ChartData chart(DateTime t)=>layer==UranianLayer.transit?engine.at(t):layer==UranianLayer.progressed?engine.progressed(birth,t):engine.solarArc(birth,t);
     final estimates=<int,double>{};
     for(final minutes in [1,5,15,60,180,360,720,1440]){
      final half=Duration(seconds:minutes*30);
      final a=chart(target.subtract(half)),b=chart(target.add(half));
      final north=signed(b.planets.last.longitude-a.planets.last.longitude)*1440/minutes;
      final south=signed(b.southNode.longitude-a.southNode.longitude)*1440/minutes;
      expect(north.isFinite,isTrue);
      expect(south.isFinite,isTrue);
      expect(south,closeTo(north,1e-8));
      estimates[minutes]=north;
      print('NODE_AUDIT mode=${mode.name} layer=${layer.name} date=$target minutes=$minutes native=$speed numerical=$north error=${(north-speed).abs()}');
     }
     if(layer==UranianLayer.transit){
      expect(estimates[5],closeTo(speed,0.001));
      expect(estimates[15],closeTo(speed,0.001));
     }else{
      expect(estimates[360],closeTo(speed,0.001));
      expect(estimates[720],closeTo(speed,0.001));
      expect(estimates[1440],closeTo(speed,0.001));
     }
    }
   }
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1'||Platform.environment['ASTRO_EPHE_PATH']==null);
}
