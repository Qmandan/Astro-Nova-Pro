import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';

void main(){
 test('First degree belongs to preceding sign only when selected',(){
  for(final profile in BoundProfile.values){
   for(var sign=0;sign<12;sign++){
    final start=sign*30.0;
    final previous=boundRuler(start-0.5,boundProfile:profile);
    for(final offset in [0.0,0.5,0.99999]){
     expect(boundRuler(start+offset,boundProfile:profile,boundary:BoundSignBoundary.firstDegreePreviousSign),previous);
    }
    for(var degree=1;degree<30;degree++){
     for(final offset in [0.0,0.5,0.99999]){
      final x=start+degree+offset;
      expect(boundRuler(x,boundProfile:profile,boundary:BoundSignBoundary.firstDegreePreviousSign),boundRuler(x,boundProfile:profile));
     }
    }
   }
  }
 });
 test('Solar Fire manual example: Aries first degree and zodiac wrap',(){
  const p=BoundProfile.solarFirePtolemaic;
  const b=BoundSignBoundary.firstDegreePreviousSign;
  expect(boundRuler(0,boundProfile:p),'Jüpiter');
  expect(boundRuler(0,boundProfile:p,boundary:b),'Satürn');
  expect(boundRuler(360,boundProfile:p,boundary:b),'Satürn');
  expect(boundRuler(1,boundProfile:p,boundary:b),'Jüpiter');
  expect(boundRuler(30.5,boundProfile:p,boundary:b),'Satürn');
  expect(boundRuler(31,boundProfile:p,boundary:b),'Venüs');
 });
}
