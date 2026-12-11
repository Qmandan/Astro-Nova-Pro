import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_presets.dart';

void main(){
 test('All layer and kind combinations have distinct reversible identities',(){
  final keys=<String>{};
  for(final layer in UranianLayer.values){
   for(final kind in UranianFactorKind.values){
    for(var n=1;n<=100;n++){
     final id=UranianFactorId(layer,kind,'$n');
     expect(keys.add(id.key),isTrue);
     expect(UranianFactorId.parse(id.key),id);
    }
   }
  }
  expect(keys.length,3500);
 });
 test('Same names across layers and body classes do not collide',(){
  final natal=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'sun');
  final transit=UranianFactorId(UranianLayer.transit,UranianFactorKind.planet,'sun');
  final arc=UranianFactorId(UranianLayer.solarArc,UranianFactorKind.planet,'sun');
  final hamburg=UranianFactorId(UranianLayer.natal,UranianFactorKind.hamburg,'cupido');
  final asteroid=UranianFactorId(UranianLayer.natal,UranianFactorKind.asteroid,'763');
  final pos=uranianFactorPositions([
   UranianFactor(natal,'Güneş',10),UranianFactor(transit,'Güneş',30),
   UranianFactor(arc,'Güneş',20),UranianFactor(hamburg,'Cupido',50),
   UranianFactor(asteroid,'Cupido',70)
  ]);
  expect(pos.length,5);
  for(final d in [22.5,45.0,90.0,180.0,360.0]){
   final f=buildUranianPreset(UranianPreset.midpointContact,[arc.key,natal.key,transit.key],dial:d,orb:0);
   expect(f.matches(pos,0),isTrue);
   final g=UranianFormula('Cupido farkı',[FormulaTerm(asteroid.key,1),FormulaTerm(hamburg.key,-1)],dial:d);
   expect(g.longitude(pos),20);
  }
  expect(()=>UranianFormula('Eksik',[FormulaTerm(transit.key,1)]).longitude({natal.key:10}),throwsStateError);
 });
 test('Reject invalid identities, duplicate factors and nonfinite coordinates',(){
  final id=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'sun');
  expect(()=>uranianFactorPositions([UranianFactor(id,'A',1),UranianFactor(id,'B',2)]),throwsArgumentError);
  expect(()=>UranianFactor(id,'A',double.nan),throwsArgumentError);
  for(final n in ['0','-1','0763','abc','1999990001']){
   expect(()=>UranianFactorId(UranianLayer.natal,UranianFactorKind.asteroid,n),throwsArgumentError);
  }
  expect(()=>UranianFactorId.parse('[2,"natal","planet","sun"]'),throwsFormatException);
 });
}
