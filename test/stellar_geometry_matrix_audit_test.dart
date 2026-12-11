import 'package:flutter_test/flutter_test.dart';
import '../lib/research.dart';
import '../lib/star_events.dart';
import '../lib/star_motion.dart';

void main(){
 test('AUDIT-11 paran inclusive tolerance across UTC midnight',(){
  final t=DateTime.utc(2025,12,31,23,59);
  for(final minutes in [0,1,5,15,30]){
   for(final sign in [-1,1]){
    for(final edge in [-1,0,1]){
     final ms=minutes*60000+edge;
     if(ms<0)continue;
     final a=StarEvent('A',t,null);
     final b=StarEvent('B',t.add(Duration(milliseconds:sign*ms)),null);
     final hits=compareEvents([a],[b],minutes.toDouble());
     final reverse=compareEvents([b],[a],minutes.toDouble());
     expect(hits.length,ms<=minutes*60000?1:0);
     expect(reverse.length,hits.length);
     if(hits.isNotEmpty){
      expect(hits.single.minutes,closeTo(ms/60000,1e-10));
      expect(reverse.single.minutes,hits.single.minutes);
     }
    }
   }
  }
  expect(compareEvents([const StarEvent('missing',null,'error')],[StarEvent('B',t,null)],30),isEmpty);
  for(final invalid in [-1.0,double.nan,double.infinity]){
   expect(()=>compareEvents([],[],invalid),throwsArgumentError);
  }
 });
 test('AUDIT-11 signed stellar coordinate changes across wrap',(){
  for(var a=0;a<360;a+=5){
   for(final delta in [-179.0,-90.0,-1.0,-0.01,0.0,0.01,1.0,90.0,179.0]){
    final b=(a+delta)%360;
    expect(signedDelta(a.toDouble(),b),closeTo(delta,1e-9));
    expect(longitudeChange(a.toDouble(),b),closeTo(delta,1e-9));
    final m=MotionComparison(StarMotion(a.toDouble(),10,(a+2)%360.0,11),StarMotion(b,12,(b+3)%360,14));
    expect(m.fixedRaChange,closeTo(delta,1e-9));
    expect(m.frameRaChange,closeTo(1,1e-9));
    expect(m.fixedDecChange,2);
    expect(m.frameDecChange,1);
   }
  }
 });
}
