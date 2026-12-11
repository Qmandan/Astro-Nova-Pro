import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_presets.dart';

void main(){
 test('Seven presets against integer arcminute reference',(){
  final rng=Random(719);
  for(final preset in UranianPreset.values){
   for(final d in [1350,2700,5400,10800,21600]){
    for(var i=0;i<200;i++){
     final a=rng.nextInt(21600),b=rng.nextInt(21600),c=rng.nextInt(21600),e=rng.nextInt(21600);
     final ids=switch(preset){
      UranianPreset.contact=>['A','B'],
      UranianPreset.midpointContact||UranianPreset.reflection=>['A','B','C'],
      _=>['A','B','C','D'],
     };
     final raw=switch(preset){
      UranianPreset.contact=>a-b,
      UranianPreset.midpointContact||UranianPreset.reflection=>2*a-b-c,
      UranianPreset.equalDifferences=>a-b-c+e,
      _=>a+b-c-e,
     };
     final midpoint=preset==UranianPreset.midpointContact||preset==UranianPreset.midpointPair;
     final period=midpoint?min(21600,2*d):d;
     final residual=raw%period;
     final expected=min(residual,period-residual)/60;
     final f=buildUranianPreset(preset,ids,dial:d/60,orb:1);
     final positions={'A':a/60,'B':b/60,'C':c/60,'D':e/60};
     expect(f.distance(positions,0),closeTo(expected,1e-9));
     expect(f.dial,period/60);
     expect(f.orb,midpoint?2:1);
     if((expected-f.orb).abs()>1e-8)expect(f.matches(positions,0),expected<f.orb);
    }
   }
  }
 });
 test('Invalid arity and settings rejected',(){
  for(final p in UranianPreset.values){
   expect(()=>buildUranianPreset(p,['A']),throwsArgumentError);
  }
  expect(()=>buildUranianPreset(UranianPreset.contact,['A','B'],dial:30),throwsArgumentError);
  expect(()=>buildUranianPreset(UranianPreset.contact,['A','B'],orb:double.nan),throwsArgumentError);
 });
 test('Full circle midpoint axis includes opposite but ordinary contact does not',(){
  final m=buildUranianPreset(UranianPreset.midpointContact,['A','B','C'],dial:360);
  final c=buildUranianPreset(UranianPreset.contact,['A','B'],dial:360);
  expect(m.matches({'A':180,'B':350,'C':10},0),isTrue);
  expect(c.matches({'A':180,'B':0},0),isFalse);
 });
}
