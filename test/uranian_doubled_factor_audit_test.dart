import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/midpoints.dart';

void main(){
 test('doubled target equation agrees with midpoint axes',(){
  for(final dial in [22.5,45.0,90.0,180.0,360.0]){
   for(var a=0;a<360;a+=15){
    for(var b=0;b<360;b+=15){
     final p=Planet('A',a.toDouble(),0),q=Planet('B',b.toDouble(),0);
     final pairs=midpoints([p,q]);
     for(final delta in [-1.01,-1.0,0.0,1.0,1.01]){
      final t=Planet('T',(a+b)/2+delta,0);
      // Doubling the equation doubles the angular residual.
      final period=dial==360?360.0:2*dial;
      final raw=(2*t.longitude-a-b).abs()%period;
      final expected=(raw<period-raw?raw:period-raw)/2;
      final hits=midpointHits([t],pairs,dial:dial,orb:1);
      expect(hits.length,expected<=1?1:0);
      if(hits.isNotEmpty)expect(hits.single.orb,closeTo(expected,1e-9));
     }
    }
   }
  }
 });
 test('opposite midpoint is included once on each dial',(){
  final a=Planet('Sun',350,0),b=Planet('Jupiter',10,0);
  for(final dial in [22.5,45.0,90.0,180.0,360.0]){
   for(final longitude in [0.0,180.0]){
    final t=Planet('MC',longitude,0);
    final hits=midpointHits([t],midpoints([a,b]),dial:dial,orb:0);
    expect(hits.length,1);
    expect(hits.single.orb,0);
   }
  }
 });
}
