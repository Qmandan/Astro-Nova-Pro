import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';
import '../lib/catalog.dart';

double delta(double a,double b)=>((a-b+180)%360-180).abs();

void main(){
 test('AUDIT-02H asteroid identifiers and catalog bounds',(){
  const ids={1:17,2:18,3:19,4:20,2060:15,5145:16,433:10433};
  for(final e in ids.entries){
   expect(swissId(e.key),e.value);
   expect(asteroid(e.key).number,e.key);
   expect(asteroid(e.key).key,'asteroid:${e.key}');
  }
  expect(()=>asteroid(-1),throwsArgumentError);
  expect(()=>asteroid(2000000000),throwsArgumentError);
 });
 test('AUDIT-02H lots day/night and zodiac wrap matrix',(){
  var count=0;
  for(final asc in [0.0,0.001,90.0,180.0,270.0,359.999]){
   for(final sun in [0.0,30.0,180.0,359.999]){
    for(final moon in [0.0,90.0,180.0,359.999]){
     final c=ChartData([Planet('Güneş',sun,1),Planet('Ay',moon,13),Planet('Kuzey Ay Düğümü',moon,-0.05)],List.generate(12,(i)=>i*30.0),asc,0);
     final d=arabicLots(c,day:true),n=arabicLots(c,day:false);
     expect(delta(d['Şans Noktası']!,asc+moon-sun),lessThan(1e-9));
     expect(delta(n['Şans Noktası']!,asc+sun-moon),lessThan(1e-9));
     expect(delta(d['Şans Noktası']!,n['Ruh Noktası']!),lessThan(1e-9));
     expect(delta(n['Şans Noktası']!,d['Ruh Noktası']!),lessThan(1e-9));
     expect(delta(d['Güney Ay Düğümü']!,moon+180),lessThan(1e-9));
     for(final x in [...d.values,...n.values]){expect(x,greaterThanOrEqualTo(0));expect(x,lessThan(360));}
     count++;
    }
   }
  }
  expect(count,96);
 });
 test('AUDIT-02H native special bodies and node consistency',(){
  final path=Platform.environment['ASTRO_EPHE_PATH'];
  expect(path,isNotNull);
  final engine=Ephemeris();
  var available=0,unavailable=0;
  for(final year in [1900,1950,2000,2025,2050]){
   for(final month in [1,4,7,10]){
    final date=DateTime.utc(year,month,1,12);
    final mean=EngineSettings(mode:EphemerisMode.swiss,path:path!,nodeMode:LunarNodeMode.meanNode).calculate(engine,date,0,0,'W');
    final truth=EngineSettings(mode:EphemerisMode.swiss,path:path,nodeMode:LunarNodeMode.trueNode).calculate(engine,date,0,0,'W');
    final extra=calculateExtra(date,path);
    expect(mean.planets.last.speed,lessThan(0));
    expect(delta(mean.planets.last.longitude,truth.planets.last.longitude),lessThan(3));
    for(final c in [mean,truth]){
     final n=c.planets.last,s=c.southNode;
     expect(delta(n.longitude,s.longitude),closeTo(180,1e-9));
     expect(s.speed,n.speed);
     expect(s.latitude,-n.latitude!);
    }
    for(final name in [...extraBodies.keys,...fixedStars]){
     final hasPosition=extra.positions.containsKey(name),hasError=extra.errors.containsKey(name);
     expect(hasPosition!=hasError,isTrue,reason:name);
     if(hasPosition){
      final x=extra.positions[name]!;
      expect(x.isFinite,isTrue);
      expect(x,greaterThanOrEqualTo(0));expect(x,lessThan(360));
      available++;
     }else{expect(extra.errors[name],isNotEmpty);unavailable++;}
    }
    expect(extra.positions['Ortalama Kuzey Ay Düğümü'],isNotNull);
    expect(delta(extra.positions['Ortalama Kuzey Ay Düğümü']!,mean.planets.last.longitude),lessThan(1e-7));
   }
  }
  print('AUDIT-02H charts=20 available=$available unavailable=$unavailable');
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
