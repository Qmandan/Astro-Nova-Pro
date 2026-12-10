import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/relationship.dart';
import '../lib/analysis.dart';
import '../lib/pro_analysis.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-07 native relationship charts',(){
  final ep=Ephemeris();
  final a=DateTime.utc(1980,2,29,6,30),b=DateTime.utc(2000,7,1,12);
  final g=geographicMidpoint(38.4,27.1,-33.87,151.2);
  final h=geographicMidpoint(-33.87,151.2,38.4,27.1);
  expect(g[0],closeTo(h[0],1e-9));
  expect(g[1],closeTo(h[1],1e-9));
  for(final zodiac in [null,...Ayanamsa.values]){
   for(final system in ['P','W']){
    final s=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,ayanamsa:zodiac,meanHouses:true);
    final x=s.calculate(ep,a,38.4,27.1,system);
    final y=s.calculate(ep,b,-33.87,151.2,system);
    final c=composite(x,y),d=composite(y,x);
    for(var i=0;i<x.planets.length;i++){
     final p=c.planets[i].longitude;
     expect(separation(p,d.planets[i].longitude),lessThan(1e-8));
     expect(separation(p,x.planets[i].longitude),closeTo(separation(x.planets[i].longitude,y.planets[i].longitude)/2,1e-8));
    }
    for(var i=0;i<12;i++){
     expect(separation(c.houses[i],d.houses[i]),lessThan(1e-8));
    }
    final orbs={0:8.0,60:5.0,90:7.0,120:7.0,180:8.0};
    final forward=crossAspects(x.planets,y.planets,orbs);
    final reverse=crossAspects(y.planets,x.planets,orbs);
    expect(forward.length,reverse.length);
    for(final f in forward){
     expect(reverse.any((r)=>r.a.name==f.b.name&&r.b.name==f.a.name&&r.angle==f.angle&&(r.orb-f.orb).abs()<1e-8),isTrue);
    }
    final dav=s.calculate(ep,davisonTime(a,b),g[0],g[1],system);
    final rev=s.calculate(ep,davisonTime(b,a),h[0],h[1],system);
    expect(separation(dav.asc,rev.asc),lessThan(1e-8));
    expect(separation(dav.mc,rev.mc),lessThan(1e-8));
    for(var i=0;i<dav.planets.length;i++){
     expect(separation(dav.planets[i].longitude,rev.planets[i].longitude),lessThan(1e-8));
    }
   }
  }
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
