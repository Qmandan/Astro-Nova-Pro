import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/pro_analysis.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-04D progressed lunar elongation and natal aspect geometry',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  final p=Predictive(ep,38.4,27.1,'P',settings:settings);
  final birth=DateTime.utc(2000,1,1,12);
  final natal=p.at(birth);
  final orbs={for(final a in [0,30,45,60,90,120,135,150,180])a:2.0};
  double distance(double a,double b)=>math.acos(math.cos((a-b)*math.pi/180))*180/math.pi;
  final quadrants=<int>{};
  var wraps=0,previous=-1.0,count=0;
  for(var year=0;year<=120;year++){
   final target=birth.add(Duration(milliseconds:(year*365.2422*86400000).round()));
   final chart=p.progressed(birth,target);
   final phase=wrap(chart.planets[1].longitude-chart.planets[0].longitude);
   quadrants.add(phase~/90);
   if(previous>=0&&phase<previous)wraps++;
   previous=phase;
   expect(distance(chart.planets[1].longitude,chart.planets[0].longitude),closeTo(phase>180?360-phase:phase,0.000001));
   final expected=<String,double>{};
   for(final n in natal.planets){
    for(final t in chart.planets){
     for(final e in orbs.entries){
      final orb=(distance(n.longitude,t.longitude)-e.key).abs();
      if(orb<=e.value)expected['${n.name}/${t.name}/${e.key}']=orb;
     }
    }
   }
   final actual=crossAspects(natal.planets,chart.planets,orbs);
   expect(actual.length,expected.length);
   for(final a in actual){
    final key='${a.a.name}/${a.b.name}/${a.angle}';
    expect(expected.containsKey(key),isTrue);
    expect(a.orb,closeTo(expected.remove(key)!,0.000001));
   }
   expect(expected,isEmpty);
   count+=actual.length;
  }
  expect(quadrants,{0,1,2,3});
  expect(wraps,greaterThanOrEqualTo(3));
  print('AUDIT-04D aspects=$count lunarCycles=$wraps');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
