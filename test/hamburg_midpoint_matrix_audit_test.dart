import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/midpoints.dart';
import '../lib/hamburg.dart';

void main(){
 test('AUDIT-10 midpoint axes and rotation invariance',(){
  for(var a=0;a<360;a+=5){
   for(var b=0;b<360;b+=5){
    final p=Planet('A',a.toDouble(),0),q=Planet('B',b.toDouble(),0);
    final m=midpoints([p,q]).single;
    final reverse=midpoints([q,p]).single;
    expect(dialDistance(m.longitude,reverse.longitude,180),closeTo(0,1e-9));
    expect(dialDistance(m.longitude*2,a+b.toDouble(),360),closeTo(0,1e-9));
    expect(dialDistance(m.longitude,m.opposite,360),180);
    expect(dialDistance(m.longitude,p.longitude,360),lessThanOrEqualTo(90));
    final rotated=midpoints([Planet('A',a+37.0,0),Planet('B',b+37.0,0)]).single;
    expect(dialDistance(rotated.longitude,m.longitude+37,180),closeTo(0,1e-9));
   }
  }
 });
 test('AUDIT-10 dial hits and inclusive orb boundaries',(){
  for(final dial in [45.0,90.0,180.0,360.0]){
   for(var a=0;a<360;a+=15){
    final p=Planet('A',a-10.0,0),q=Planet('B',a+10.0,0);
    final pairs=midpoints([p,q]);
    for(final delta in [-1.01,-1.0,-0.5,0.0,0.5,1.0,1.01]){
     for(final shift in [0.0,180.0,dial]){
      final c=Planet('C',a+shift+delta,0);
      final hits=midpointHits([p,q,c],pairs,dial:dial,orb:1);
      expect(hits.length,delta.abs()<=1?1:0);
      if(hits.isNotEmpty){expect(hits.single.point,c);expect(hits.single.orb,closeTo(delta.abs(),1e-9));}
     }
    }
   }
  }
  for(final invalid in [-1.0,double.nan,double.infinity]){
   expect(()=>midpointHits([],[],orb:invalid),throwsArgumentError);
  }
 });
 test('AUDIT-10 Hamburg pictures cardinality and independent vector identity',(){
  for(var n=3;n<=15;n++){
   final points=List.generate(n,(i)=>Planet('P$i',(i*137.5)%360,0));
   final pictures=planetPictures(points);
   expect(pictures.length,n*(n-1)*(n-2)~/2);
   final keys=<String>{};
   for(final p in pictures){
    expect(p.a,isNot(p.b));expect(p.a,isNot(p.c));expect(p.b,isNot(p.c));
    expect(keys.add('${p.a.name}/${p.b.name}/${p.c.name}'),isTrue);
    final angle=(p.a.longitude+p.b.longitude-p.c.longitude)*math.pi/180;
    final actual=p.longitude*math.pi/180;
    expect(math.sin(actual),closeTo(math.sin(angle),1e-9));
    expect(math.cos(actual),closeTo(math.cos(angle),1e-9));
   }
  }
 });
}
