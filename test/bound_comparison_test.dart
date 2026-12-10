import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/bound_comparison.dart';
void main(){
 test('Gemini historical and legacy profiles differ',(){
  final r=compareBoundRulers(82);
  expect(r,{
   BoundProfile.egyptian:'Mars',
   BoundProfile.legacyPtolemy:'Mars',
   BoundProfile.lilly1647:'Satürn',
   BoundProfile.solarFirePtolemaic:'Satürn',
  });
  expect(boundProfilesDisagree(82),isTrue);
 });
 test('Explicit subset and boundary convention',(){
  const profiles=[BoundProfile.lilly1647,BoundProfile.solarFirePtolemaic];
  expect(compareBoundRulers(0.5,profiles:profiles).values,everyElement('Jüpiter'));
  expect(compareBoundRulers(0.5,profiles:profiles,boundary:BoundSignBoundary.firstDegreePreviousSign).values,everyElement('Satürn'));
  expect(boundProfilesDisagree(82,profiles:profiles),isFalse);
  expect(compareBoundRulers(360.5),compareBoundRulers(0.5));
  expect(()=>compareBoundRulers(double.nan),throwsArgumentError);
 });

 test('Term profile comparison transfers exactly two points',(){
  final scores=compareEssentialScores(82,day:true);
  final legacy=scores[BoundProfile.legacyPtolemy]!;
  final expected=Map<String,int>.of(legacy);
  expected['Mars']=expected['Mars']!-2;
  expected['Satürn']=expected['Satürn']!+2;
  expect(scores[BoundProfile.lilly1647],expected);
  expect(scores[BoundProfile.solarFirePtolemaic],expected);
  expect(scores[BoundProfile.egyptian],legacy);
 });
 test('Score comparison preserves total points across zodiac and sects',(){
  for(var degree=0;degree<360;degree++){
   for(final day in [true,false]){
    for(final boundary in BoundSignBoundary.values){
     final scores=compareEssentialScores(degree+0.5,day:day,boundary:boundary);
     expect(scores.values.map((s)=>s.values.fold<int>(0,(a,b)=>a+b)).toSet().length,1);
    }
   }
  }
 });
}
