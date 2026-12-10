import 'dart:io';
import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';

double d(int s,int a,int m,int n)=>s*30+a+m/60+n/3600;
double residual(double a,double b)=>((a-b+180)%360-180).abs()*3600;
void main(){
 final env=Platform.environment;
 test('AUDIT-02J three Solar Fire reports: planets and house convention comparison',(){
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  final house=engine.lib.lookupFunction<ffi.Int32 Function(ffi.Double,ffi.Int32,ffi.Double,ffi.Double,ffi.Int32,ffi.Pointer<ffi.Double>,ffi.Pointer<ffi.Double>),int Function(double,int,double,double,int,ffi.Pointer<ffi.Double>,ffi.Pointer<ffi.Double>)>('swe_houses_ex');
  final dates=[DateTime.utc(1980,1,1,12),DateTime.utc(2025,1,1,9),DateTime.utc(2025,7,1,2)];
  final lats=[51+29/60,38+25/60,-(33+52/60)];
  final lons=[0.0,27+8/60,151+12/60];
  final refs=[
   [d(0,23,56,51),d(2,0,58,10),d(2,21,52,55),d(3,9,28,18),d(3,28,53,43),d(4,27,27,37),d(6,8,20,51),d(6,13,27,33)],
   [d(11,19,5,17),d(1,2,10,53),d(2,1,14,58),d(2,23,56,31),d(3,15,40,24),d(4,11,22,18),d(5,25,21,3),d(0,6,51,43)],
   [d(6,16,7,57),d(7,21,28,9),d(8,17,9,40),d(9,9,43,40),d(10,3,44,5),d(11,4,10,57),d(0,7,0,22),d(8,26,46,42)]
  ];
  final planets=[
   [d(9,10,13,27),d(2,29,44,10),d(8,28,43,13),d(10,12,0,49),d(5,14,3,23),d(5,10,11,20),d(5,26,59,31),d(7,24,4,17),d(8,20,56,27),d(6,21,36,51),d(5,0,23,21)],
   [d(9,11,11,45),d(9,28,58,12),d(8,20,21,15),d(10,28,6,51),d(4,1,47,39),d(2,13,10,32),d(11,14,33,9),d(1,23,37,36),d(11,27,18,10),d(10,1,4,34),d(0,0,48,14)],
   [d(3,9,30,51),d(5,20,9,36),d(4,5,11,52),d(1,26,5,27),d(5,7,49,0),d(3,4,50,6),d(0,1,48,42),d(1,29,42,41),d(0,2,10,17),d(10,3,8,21),d(11,21,3,42)]
  ];
  final cusps=calloc<ffi.Double>(13),angles=calloc<ffi.Double>(10);
  final failures=<String>[];
  try{
   for(var i=0;i<3;i++){
    final c=settings.calculate(engine,dates[i],lats[i],lons[i],'P');
    for(var k=0;k<11;k++){
     final e=residual(c.planets[k].longitude,planets[i][k]);
     print('AUDIT-02J chart=$i planet=${c.planets[k].name} residual_arcsec=$e');
     if(e>=5)failures.add('chart=$i planet=$k residual=$e');
    }
    final mean=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true).calculate(engine,dates[i],lats[i],lons[i],'P');
    expect(mean.settings.meanHouses,isTrue);
    for(var k=0;k<11;k++){expect(residual(mean.planets[k].longitude,c.planets[k].longitude),lessThan(0.000001));}
    for(var k=0;k<12;k++){expect(residual(mean.houses[k],(refs[i][k%6]+(k>=6?180:0))%360),lessThan(5));}
    expect(residual(mean.asc,refs[i][0]),lessThan(5));
    expect(residual(mean.mc,(refs[i][3]+180)%360),lessThan(5));
    expect(residual(mean.vertex!,refs[i][6]),lessThan(5));
    expect(residual(arabicLots(mean,day:mean.isDay!)['Şans Noktası']!,refs[i][7]),lessThan(5));
    final jd=2440587.5+dates[i].millisecondsSinceEpoch/86400000.0;
    for(final flag in [0,64]){
     expect(house(jd,flag,lats[i],lons[i],80,cusps,angles),0);
     for(var k=0;k<12;k++){
      final e=residual(cusps[k+1],(refs[i][k%6]+(k>=6?180:0))%360);
      if(flag==64&&e>=5)failures.add('chart=$i mean house=$k residual=$e');
      print('AUDIT-02J chart=$i flag=$flag house=${k+1} residual_arcsec=$e');
     }
     if(flag==64&&residual(angles[3],refs[i][6])>=5)failures.add('chart=$i mean Vertex');
     print('AUDIT-02J chart=$i flag=$flag Vertex residual_arcsec=${residual(angles[3],refs[i][6])}');
     final fortune=evaluateLot(angles[0],c.planets[1].longitude,c.planets[0].longitude,day:c.isDay!);
     if(flag==64&&residual(fortune,refs[i][7])>=5)failures.add('chart=$i mean Fortune');
     print('AUDIT-02J chart=$i flag=$flag Fortune residual_arcsec=${residual(fortune,refs[i][7])}');
    }
   }
  }finally{calloc.free(cusps);calloc.free(angles);}
  expect(failures,isEmpty);
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
