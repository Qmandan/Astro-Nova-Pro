import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double distance(double a,double b)=>((a-b+180)%360-180).abs();
double degree(int sign,int d,int m)=>sign*30+d+m/60;
void main(){
 final env=Platform.environment;
 test('Solar Fire screenshot Greenwich 2000-01-01 12 GMT',(){
  // User supplied Solar Fire wheel, tropical geocentric Placidus true node.
  // Display precision is one arcminute; allow one arcminute plus epsilon.
  final planets=[
   degree(9,10,22),degree(7,13,19),degree(9,1,53),
   degree(8,1,33),degree(10,27,57),degree(0,25,15),
   degree(1,10,23),degree(10,14,48),degree(10,3,11),
   degree(8,11,27),degree(4,3,57),
  ];
  final houses=[
   degree(0,24,16),degree(2,1,9),degree(2,22,1),
   degree(3,9,36),degree(3,29,3),degree(4,27,42),
   degree(6,24,16),degree(8,1,9),degree(8,22,1),
   degree(9,9,36),degree(9,29,3),degree(10,27,42),
  ];
  final e=Ephemeris();
  for(final mode in EphemerisMode.values){
   final path=mode==EphemerisMode.jpl?env['ASTRO_JPL_PATH']:env['ASTRO_EPHE_PATH'];
   if(mode==EphemerisMode.jpl&&path==null)continue;
   final c=e.calculate(DateTime.utc(2000,1,1,12),51+29/60,0,'P',mode:mode,path:path??'',jplFile:env['ASTRO_JPL_FILE']??'de440.eph');
   for(var i=0;i<11;i++){
    expect(distance(c.planets[i].longitude,planets[i]),lessThan(1/60+0.0001),reason:'$mode ${c.planets[i].name}');
   }
   for(var i=0;i<12;i++){
    expect(distance(c.houses[i],houses[i]),lessThan(1/60+0.0001),reason:'$mode house ${i+1}');
   }
   expect(distance(c.asc,houses[0]),lessThan(1/60+0.0001));
   expect(distance(c.mc,houses[9]),lessThan(1/60+0.0001));
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
