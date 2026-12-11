import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/catalog.dart';
import '../lib/catalog_engine.dart';
import '../lib/hamburg.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_layer_catalog.dart';
import '../lib/midpoints.dart';

void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Native Hamburg and asteroid layers use correct epochs and arc',(){
  final engine=Predictive(Ephemeris(),38.42,27.14,'P');
  for(final birth in [DateTime.utc(1980,1,1,12),DateTime.utc(2000,6,15,8),DateTime.utc(2020,12,31,23)]){
   for(final years in [1,10,25]){
    final target=DateTime.utc(birth.year+years,birth.month,birth.day,birth.hour);
    final progressed=engine.progressedTime(birth,target);
    final arc=engine.solarArc(birth,target).planets.first.longitude-engine.at(birth).planets.first.longitude;
    final layers={UranianLayer.natal,UranianLayer.transit,UranianLayer.solarArc,UranianLayer.progressed};
    final factors=calculateUranianCatalogLayers(engine,birth,target,layers,path!,hamburg:hamburgNames.toSet(),asteroids:{1,2,3,4});
    final positions=uranianFactorPositions(factors);
    expect(positions.length,48);
    for(final layer in layers){
     final epoch=layer==UranianLayer.transit?target:layer==UranianLayer.progressed?progressed:birth;
     final shift=layer==UranianLayer.solarArc?arc:0.0;
     final h=hamburgPoints(epoch,path);
     expect(h.errors,isEmpty);
     for(final p in h.points){
      final id=UranianFactorId(layer,UranianFactorKind.hamburg,p.name);
      expect(dialDistance(positions[id.key]!,p.longitude+shift,360),lessThan(1e-8));
     }
     final r=calculateCatalog(epoch,path,[for(final n in [1,2,3,4])asteroid(n)]);
     expect(r.errors,isEmpty);
     for(final p in r.positions){
      final id=UranianFactorId(layer,UranianFactorKind.asteroid,p.entry.number.toString());
      expect(dialDistance(positions[id.key]!,p.longitude+shift,360),lessThan(1e-8));
     }
    }
   }
  }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1');
 test('Invalid arc and unknown Hamburg names are rejected before native calculation',(){
  final t=DateTime.utc(2000);
  expect(()=>uranianCatalogLayer(UranianLayer.solarArc,t,'',solarArc:null),throwsArgumentError);
  expect(()=>uranianCatalogLayer(UranianLayer.transit,t,'',solarArc:1),throwsArgumentError);
  expect(()=>uranianCatalogLayer(UranianLayer.natal,t,'',hamburg:{'Unknown'}),throwsArgumentError);
 });
}
