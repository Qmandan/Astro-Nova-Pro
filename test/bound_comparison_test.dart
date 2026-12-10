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
}
