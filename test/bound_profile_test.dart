import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
void main(){
 test('Explicit bound profiles preserve legacy calculations',(){
 for(var i=0;i<360;i++){
 for(final offset in [0.0,0.5,0.99999]){
 final l=i+offset;
 expect(boundRuler(l,boundProfile:BoundProfile.egyptian),boundRuler(l));
 expect(boundRuler(l,boundProfile:BoundProfile.legacyPtolemy),boundRuler(l,usePtolemy:true));
 }
 }
 expect(boundRuler(0,usePtolemy:true,boundProfile:BoundProfile.egyptian),boundRuler(0));
 });
}
