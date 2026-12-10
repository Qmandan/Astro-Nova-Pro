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
}
