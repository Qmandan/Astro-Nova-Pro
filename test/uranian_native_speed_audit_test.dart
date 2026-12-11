import 'dart:io';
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
 test('Native factor speeds agree with calendar longitude differences',(){
  final birth=DateTime.utc(1980,1,1,12);
  final layers={UranianLayer.natal,UranianLayer.transit,UranianLayer.progressed,UranianLayer.solarArc};
  for(final lat in [0.0,38.42,-33.86,60.0]){
   final engine=Predictive(Ephemeris(),lat,27.14,'P');
   for(final target in [DateTime.utc(2000,6,15,8),DateTime.utc(2024,4,10,12),DateTime.utc(2025,1,1)]){
    List<UranianFactor> factors(DateTime t)=>[
     ...calculateUranianLayers(engine,birth,t,layers),
     ...calculateUranianCatalogLayers(engine,birth,t,layers,path!,hamburg:hamburgNames.toSet(),asteroids:{1,2,3,4})
    ];
    final ids=factors(target).map((f)=>f.id).toList();
    final speeds=nativeUranianSpeeds(engine,birth,target,ids,path!);
    final before=uranianFactorPositions(factors(target.subtract(const Duration(seconds:30))));
    final slowBefore=uranianFactorPositions(factors(target.subtract(const Duration(hours:3))));
    final slowAfter=uranianFactorPositions(factors(target.add(const Duration(hours:3))));
    final after=uranianFactorPositions(factors(target.add(const Duration(seconds:30))));
    expect(speeds.length,ids.length);
    for(final id in ids){
     final slow=id.layer==UranianLayer.progressed||id.layer==UranianLayer.solarArc;
     final expected=slow?signed(slowAfter[id.key]!-slowBefore[id.key]!)*4:signed(after[id.key]!-before[id.key]!)*1440;
     final tolerance=id.kind==UranianFactorKind.personalPoint?0.05+expected.abs()*0.0002:0.001;
     expect(speeds[id.key],closeTo(expected,tolerance),reason:id.key);
    }
   }
  }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1');
 test('Angle derivative handles zero crossing and rejects discontinuity',(){
  final t=DateTime.utc(2025);
  expect(checkedAngleSpeed(t,(x)=>wrap(x.difference(t).inMicroseconds/86400000000*360)),closeTo(360,1e-7));
  expect(()=>checkedAngleSpeed(t,(x)=>x.isBefore(t)?0:180),throwsStateError);
 });
}
