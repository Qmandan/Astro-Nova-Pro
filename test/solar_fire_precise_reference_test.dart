import 'dart:io';
import 'dart:ffi' as ffi;
import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';

double d(int sign,int deg,int min,int sec)=>sign*30+deg+min/60+sec/3600;
void main(){
 final env=Platform.environment;
 test('Solar Fire Greenwich precise chart analysis reference',(){
  final date=DateTime.utc(2000,1,1,12);
  final path=env['ASTRO_EPHE_PATH']!;
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:path,meanHouses:true);
  final engine=Ephemeris();
  final c=settings.calculate(engine,date,51+29/60,0,'P');
  expect(c.settings.meanHouses,isTrue);
  print('AUDIT-02H native Swiss version=${engine.version()}');
  final jd=2451545.0;
  final sid=engine.lib.lookupFunction<ffi.Double Function(ffi.Double),double Function(double)>('swe_sidtime')(jd);
  final dt=engine.lib.lookupFunction<ffi.Double Function(ffi.Double),double Function(double)>('swe_deltat')(jd)*86400;
  print('AUDIT-02H sidereal_seconds=${sid*3600} solar_fire_seconds=67311 delta_t_seconds=$dt');
  final house=engine.lib.lookupFunction<HouseN,HouseD>('swe_houses');
  final cusps=calloc<ffi.Double>(13),angles=calloc<ffi.Double>(10);
  try{
   for(final lat in [51+28/60,51+29/60,51.4779]){
    for(final lon in [0.0,-0.0015,0.0015]){
     house(jd,lat,lon,80,cusps,angles);
     print('AUDIT-02H diagnostic lat=$lat lon=$lon ASC=${angles[0]} MC=${angles[1]} ARMC=${angles[2]} Vertex=${angles[3]}');
    }
   }
  }finally{calloc.free(cusps);calloc.free(angles);}
  final extra=calculateExtra(date,path,settings:settings);
  var count=0;
  final failures=<String>[];
  void check(String name,double actual,double expected){
   final residual=((actual-expected+180)%360-180).abs()*3600;
   print('AUDIT-02H Solar Fire $name actual=$actual expected=$expected residual_arcsec=$residual');
   if(residual>=5)failures.add('$name: $residual arcsec');
   count++;
  }
  final planets=[d(9,10,22,8),d(7,13,19,25),d(9,1,53,21),d(8,1,33,56),d(10,27,57,47),d(0,25,15,11),d(1,10,23,44),d(10,14,48,33),d(10,3,11,34),d(8,11,27,17),d(4,3,57,14)];
  final houses=[d(0,24,16,50),d(2,1,9,11),d(2,22,1,37),d(3,9,36,50),d(3,29,3,43),d(4,27,42,2),d(6,24,16,50),d(8,1,9,11),d(8,22,1,37),d(9,9,36,50),d(9,29,3,43),d(10,27,42,2)];
  for(var i=0;i<planets.length;i++){check(c.planets[i].name,c.planets[i].longitude,planets[i]);}
  for(var i=0;i<houses.length;i++){check('house ${i+1}',c.houses[i],houses[i]);}
  final reference={'Chiron':d(8,11,37,3),'Vesta':d(8,5,58,19),'Pallas':d(4,14,2,35),'Juno':d(9,7,59,45),'Ceres':d(6,4,27,10),'Ortalama Lilith':d(8,23,27,51)};
  for(final entry in reference.entries){expect(extra.positions[entry.key],isNotNull);check(entry.key,extra.positions[entry.key]!,entry.value);}
  check('Vertex',c.vertex!,d(6,8,28,20));
  check('Anti-Vertex derived',c.antiVertex!,d(0,8,28,20));
  expect(c.isDay,isTrue);
  final lots=arabicLots(c,day:c.isDay!);
  check('Fortune',lots['Şans Noktası']!,d(10,27,14,8));
  check('South node',lots['Güney Ay Düğümü']!,d(10,3,57,14));
  expect(count,33);
  expect(failures,isEmpty,reason:'All Solar Fire residuals evaluated before assertion');
 },skip:env['ASTRO_NATIVE_TEST']!='1');

 test('Solar Fire mean houses diagnostic at both Greenwich latitudes',(){
  final engine=Ephemeris();
  final house=engine.lib.lookupFunction<ffi.Int32 Function(ffi.Double,ffi.Int32,ffi.Double,ffi.Double,ffi.Int32,ffi.Pointer<ffi.Double>,ffi.Pointer<ffi.Double>),int Function(double,int,double,double,int,ffi.Pointer<ffi.Double>,ffi.Pointer<ffi.Double>)>('swe_houses_ex');
  final cusps=calloc<ffi.Double>(13),angles=calloc<ffi.Double>(10);
  final refs=[
   [d(0,24,15,53),d(2,1,8,19),d(2,22,1,12),d(3,9,36,50),d(3,29,4,6),d(4,27,42,38),d(6,8,28,15)],
   [d(0,24,16,50),d(2,1,9,11),d(2,22,1,37),d(3,9,36,50),d(3,29,3,43),d(4,27,42,2),d(6,8,28,20)]
  ];
  try{
   for(var i=0;i<2;i++){
    expect(house(2451545.0,64,51+(28+i)/60,0,80,cusps,angles),0);
    for(var k=0;k<13;k++){
     final actual=k==12?angles[3]:cusps[k+1];
     final expected=k==12?refs[i][6]:(refs[i][k%6]+(k>=6?180:0))%360;
     final residual=((actual-expected+180)%360-180).abs()*3600;
     print('AUDIT-02H NONUT latitude=${28+i} point=$k residual_arcsec=$residual');
     expect(residual,lessThan(5));
    }
   }
  }finally{calloc.free(cusps);calloc.free(angles);}
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
