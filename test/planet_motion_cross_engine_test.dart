import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

double signedDelta(double a,double b)=>((a-b+180)%360)-180;

void main(){
 final env=Platform.environment;
 final enabled=env['ASTRO_NATIVE_TEST']=='1';
 test('AUDIT-02F/G three engines and finite difference motion',(){
  expect(env['ASTRO_EPHE_PATH'],isNotNull);
  expect(env['ASTRO_JPL_PATH'],isNotNull);
  final engine=Ephemeris();
  final settings=[
   EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!),
   const EngineSettings(mode:EphemerisMode.moshier),
   EngineSettings(mode:EphemerisMode.jpl,path:env['ASTRO_JPL_PATH']!,jplFile:env['ASTRO_JPL_FILE']??'de440.eph'),
  ];
  var comparisons=0,motion=0,retrograde=0,direct=0,wraps=0;
  var maxLongitude=0.0,maxLatitude=0.0,maxSpeed=0.0,maxMotion=0.0;
  for(final year in [1900,1950,2000,2024,2025,2050]){
   for(final month in [1,3,6,9,12]){
    for(final day in [1,15]){
     final date=DateTime.utc(year,month,day,12,34,56);
     final charts=settings.map((s)=>s.calculate(engine,date,38.46,27.1,'P')).toList();
     for(var i=0;i<10;i++){
      for(var a=0;a<3;a++){
       for(var b=a+1;b<3;b++){
        final p=charts[a].planets[i],q=charts[b].planets[i];
        expect(p.name,q.name);
        final lon=signedDelta(p.longitude,q.longitude).abs();
        final lat=(p.latitude!-q.latitude!).abs();
        final speed=(p.speed-q.speed).abs();
        maxLongitude=math.max(maxLongitude,lon);
        maxLatitude=math.max(maxLatitude,lat);
        maxSpeed=math.max(maxSpeed,speed);
        expect(lon,lessThan(5/3600),reason:'$date ${p.name} $a/$b longitude');
        expect(lat,lessThan(3/3600),reason:'$date ${p.name} $a/$b latitude');
        expect(speed,lessThan(0.001),reason:'$date ${p.name} $a/$b speed');
        comparisons+=3;
       }
      }
     }
     for(var a=0;a<3;a++){
      final before=settings[a].calculate(engine,date.subtract(const Duration(minutes:5)),38.46,27.1,'P');
      final after=settings[a].calculate(engine,date.add(const Duration(minutes:5)),38.46,27.1,'P');
      for(var i=0;i<10;i++){
       final p=charts[a].planets[i];
       final measured=signedDelta(after.planets[i].longitude,before.planets[i].longitude)*144;
       final error=(measured-p.speed).abs();
       maxMotion=math.max(maxMotion,error);
       expect(error,lessThan(0.001),reason:'$date ${p.name} engine $a motion');
       if(p.speed<0)retrograde++;else if(p.speed>0)direct++;
       motion++;
      }
     }
    }
   }
  }
  // Explicitly find the tropical Sun's March zero-degree crossing.
  for(final s in settings){
   final a=s.calculate(engine,DateTime.utc(2024,3,19),0,0,'W').planets.first;
   final b=s.calculate(engine,DateTime.utc(2024,3,21),0,0,'W').planets.first;
   expect(a.longitude,greaterThan(350));
   expect(b.longitude,lessThan(10));
   expect(signedDelta(b.longitude,a.longitude),inInclusiveRange(1.5,2.5));
   wraps++;
  }
  expect(comparisons,5400);
  expect(motion,1800);
  expect(retrograde,greaterThan(0));
  expect(direct,greaterThan(0));
  expect(wraps,3);
  print('AUDIT-02FG comparisons=$comparisons motion=$motion direct=$direct retrograde=$retrograde wraps=$wraps max_lon_arcsec=${maxLongitude*3600} max_lat_arcsec=${maxLatitude*3600} max_speed_deg_day=$maxSpeed max_motion_deg_day=$maxMotion');
 },skip:!enabled);
}
