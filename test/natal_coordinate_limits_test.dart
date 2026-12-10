import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final enabled=Platform.environment['ASTRO_NATIVE_TEST']=='1';
 test('invalid coordinates and unknown house system are rejected',(){
  final e=Ephemeris();
  final date=DateTime.utc(2000,1,1,12);
  for(final lat in [90.0,-90.0,91.0,double.nan,double.infinity]){
   expect(()=>e.calculate(date,lat,0,'W'),throwsArgumentError);
  }
  for(final lon in [181.0,-181.0,double.nan,double.infinity]){
   expect(()=>e.calculate(date,0,lon,'W'),throwsArgumentError);
  }
  expect(()=>e.calculate(date,0,0,'?'),throwsArgumentError);
 },skip:!enabled);
 test('polar Placidus and Koch fail explicitly; equal and whole sign remain usable',(){
  final e=Ephemeris();
  final date=DateTime.utc(2000,1,1,12);
  for(final lat in [-80.0,-70.0,70.0,80.0]){
   for(final system in ['P','K']){
    expect(()=>e.calculate(date,lat,0,system),throwsStateError,reason:'$lat $system');
   }
   for(final system in ['E','W']){
    final c=e.calculate(date,lat,0,system);
    expect(c.houses.length,12);
    expect(c.houses.every((x)=>x.isFinite&&x>=0&&x<360),isTrue);
    for(var i=0;i<12;i++){
     expect((c.houses[(i+1)%12]-c.houses[i])%360,closeTo(30,0.000001));
    }
   }
  }
 },skip:!enabled);

 test('longitude seam and high latitude equal house invariants',(){
  final e=Ephemeris();
  final date=DateTime.utc(2024,2,29,23,59,59);
  double delta(double a,double b)=>((a-b+180)%360-180).abs();
  for(final lat in [-89.9,-80.0,-66.6,-23.44,0.0,23.44,66.6,80.0,89.9]){
   for(final system in ['E','W']){
    final a=e.calculate(date,lat,-180,system);
    final b=e.calculate(date,lat,180,system);
    expect(delta(a.asc,b.asc),lessThan(0.0001));
    expect(delta(a.mc,b.mc),lessThan(0.0001));
    for(var i=0;i<12;i++){
     expect(a.houses[i].isFinite,isTrue);
     expect(delta(a.houses[i],b.houses[i]),lessThan(0.0001));
     expect((a.houses[(i+1)%12]-a.houses[i])%360,closeTo(30,0.000001));
    }
   }
  }
 },skip:!enabled);
 test('geocentric planets do not change with geographic coordinates',(){
  final e=Ephemeris();
  final date=DateTime.utc(2024,2,29,12);
  final base=e.calculate(date,0,0,'W');
  for(final lat in [-80.0,-45.0,45.0,80.0]){
   for(final lon in [-179.9,-90.0,90.0,179.9]){
    final c=e.calculate(date,lat,lon,'W');
    expect(c.planets.length,base.planets.length);
    for(var i=0;i<c.planets.length;i++){
     expect(c.planets[i].longitude,closeTo(base.planets[i].longitude,0.0000001));
     expect(c.planets[i].speed,closeTo(base.planets[i].speed,0.0000001));
    }
   }
  }
 },skip:!enabled);
}
