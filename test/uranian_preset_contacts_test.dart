import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_presets.dart';
import '../lib/uranian_formula_contacts.dart';
void main(){
 test('Midpoint presets preserve physical orb in both motion directions',(){
  final a=DateTime.utc(2024),b=a.add(const Duration(days:2));
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   for(final direction in [-1,1]){
    for(final preset in [UranianPreset.midpointContact,UranianPreset.midpointPair]){
     final pair=preset==UranianPreset.midpointPair;
     final f=buildUranianPreset(preset,pair?['A','B','C','D']:['A','B','C'],dial:dial,orb:0.5);
     final r=scanUranianFormula(a,b,f,null,(t){
      final d=t.difference(a).inMicroseconds/86400000000;
      final x=(360+direction*(d-1))%360;
      return {'A':x,'B':pair?x:0.0,'C':0.0,'D':0.0};
     },(_)=>{'A':direction.toDouble(),'B':pair?direction.toDouble():0.0,'C':0.0,'D':0.0},speedBound:3,accelerationBound:1);
     expect(r.contacts.length,3);
     for(var i=0;i<3;i++){
      expect(r.contacts[i].utc.difference(a.add(Duration(hours:12+12*i))).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
     }
    }
   }
  }
 });
}
