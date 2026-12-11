import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_station_scan.dart';

void main(){
 final start=DateTime.utc(2024);
 final end=start.add(const Duration(days:1));
 double day(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Bounded noise cannot certify an interval containing a true station',(){
  for(final error in [0.00001,0.0001,0.001]){
   for(final center in [0.2,0.5,0.8]){
    final scan=scanEquationStations(start,end,(t)=>day(t)-center+error*math.sin(day(t)*100000),accelerationBound:1,speedErrorBound:error);
    final root=start.add(Duration(microseconds:(center*86400000000).round()));
    expect(scan.unresolved.any((r)=>!root.isBefore(r.$1)&&!root.isAfter(r.$2)),isTrue);
    expect(scan.certified,isFalse);
   }
  }
 });
 test('Two close genuine reversals are not excluded by noise bounds',(){
  for(final width in [0.01,0.001,0.0001]){
   final error=width*width/10;
   final scan=scanEquationStations(start,end,(t)=>math.pow(day(t)-0.5,2).toDouble()-width*width+error*math.sin(day(t)*100000),accelerationBound:1,speedErrorBound:error);
   for(final root in [0.5-width,0.5+width]){
    final utc=start.add(Duration(microseconds:(root*86400000000).round()));
    expect(scan.unresolved.any((r)=>!utc.isBefore(r.$1)&&!utc.isAfter(r.$2)),isTrue);
   }
  }
 });
 test('Uncertain sign does not create a definite crossing',(){
  final scan=scanEquationStations(start,start.add(const Duration(minutes:1)),(t)=>0.00001*math.sin(day(t)*100000),accelerationBound:1,speedErrorBound:0.00002);
  expect(scan.stations,isEmpty);
  expect(scan.certified,isFalse);
 });
 test('Clearly positive speed can still exclude stations',(){
  final scan=scanEquationStations(start,end,(t)=>2+0.01*math.sin(day(t)*100000),accelerationBound:1,speedErrorBound:0.01);
  expect(scan.certified,isTrue);
  expect(scan.stations,isEmpty);
 });
 test('Invalid uncertainty and inconsistent bounds fail closed',(){
  for(final error in [-1.0,double.nan,double.infinity]){
   expect(()=>scanEquationStations(start,end,day,accelerationBound:1,speedErrorBound:error),throwsArgumentError);
  }
  expect(()=>scanEquationStations(start,end,(t)=>10*day(t),accelerationBound:1,speedErrorBound:0.01),throwsStateError);
 });
}
