import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_station_scan.dart';

void main(){
 final start=DateTime.utc(2025);
 final end=start.add(const Duration(days:1));
 double day(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Certifies nonzero speed with valid acceleration bound',(){
  for(final sign in [-1,1]){
   final r=scanEquationStations(start,end,(t)=>sign*(2+day(t)),accelerationBound:1);
   expect(r.certified,isTrue);
   expect(r.stations,isEmpty);
  }
 });
 test('Analytic close reversal pairs are isolated without claiming uniqueness',(){
  for(final center in [0.1,0.3,0.5,0.7,0.9]){
   for(final width in [0.01,0.001,0.0001]){
    final r=scanEquationStations(start,end,(t)=>(day(t)-center)*(day(t)-center)-width*width,accelerationBound:2);
    expect(r.certified,isFalse);
    for(final root in [center-width,center+width]){
     expect(r.unresolved.any((p)=>day(p.$1)<=root&&day(p.$2)>=root),isTrue);
     expect(r.stations.any((t)=>(day(t)-root).abs()*86400<=1),isTrue);
    }
   }
  }
 });
 test('Tangency remains explicitly unresolved',(){
  final r=scanEquationStations(start,end,(t)=>(day(t)-0.5)*(day(t)-0.5),accelerationBound:1,budget:10000);
  expect(r.certified,isFalse);
  expect(r.unresolved.any((p)=>day(p.$1)<=0.5&&day(p.$2)>=0.5),isTrue);
 });
 test('Budget exhaustion and invalid bound are not silently accepted',(){
  final r=scanEquationStations(start,end,(_)=>0,accelerationBound:1,budget:10);
  expect(r.certified,isFalse);
  expect(()=>scanEquationStations(start,end,(t)=>day(t)*10,accelerationBound:1),throwsStateError);
  expect(()=>scanEquationStations(start,end,(_)=>double.nan,accelerationBound:1),throwsStateError);
 });
}
