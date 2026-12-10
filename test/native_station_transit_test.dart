import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03B real retrograde and direct station detection',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  ChartData sample(DateTime t)=>settings.calculate(ep,t,38.4,27.1,'P');
  final natal=sample(DateTime.utc(2000,1,1,12));
  final cases=[
   (2,DateTime.utc(2025,3,14),true),
   (2,DateTime.utc(2025,4,6),false),
   (3,DateTime.utc(2025,3,1),true),
   (3,DateTime.utc(2025,4,12),false),
   (4,DateTime.utc(2025,2,23),false),
   (4,DateTime.utc(2024,12,6),true),
  ];
  for(final (index,start,retro) in cases){
   final end=start.add(const Duration(days:3));
   final name=natal.planets[index].name;
   final label='$name: ${retro?'Retro başlangıcı':'Direkt hareket'}';
   final event=DynamicReport(sample).scan(start,end,natal,{}, {name}).where((e)=>e.label==label).single;
   double speed(DateTime t)=>sample(t).planets[index].speed;
   expect(speed(event.utc.subtract(const Duration(seconds:2)))<0,!retro);
   expect(speed(event.utc.add(const Duration(seconds:2)))<0,retro);
   var a=start;
   var found=0;
   while(a.isBefore(end)){
    final b=a.add(const Duration(minutes:30));
    if((speed(a)<0)!=(speed(b)<0)){
     found++;
     expect(event.utc.isBefore(a),isFalse);
     expect(event.utc.isAfter(b.add(const Duration(seconds:1))),isFalse);
    }
    a=b;
   }
   expect(found,1);
   print('AUDIT-03B $label ${event.utc}');
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
