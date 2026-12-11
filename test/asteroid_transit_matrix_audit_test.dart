import 'package:flutter_test/flutter_test.dart';
import '../lib/asteroid_transits.dart';
import '../lib/ephemeris.dart';

void main(){
 test('AUDIT-11 asteroid exact aspects in both directions',(){
  final start=DateTime.utc(2025);
  var count=0;
  for(final target in [0.0,30.0,179.0,359.0]){
   for(final angle in [0,60,90,120,180]){
    for(final offset in <double>{(target+angle)%360,(target-angle)%360}){
     for(final direction in [-1,1]){
      final events=scanAsteroids(start,start.add(const Duration(hours:6)),(t){
       final h=t.difference(start).inMilliseconds/3600000;
       return [Planet('asteroid:1',(offset+direction*(h-2.25))%360,direction*24.0)];
      },[Planet('target',target,0)],{'asteroid:1'},angles:{angle});
      expect(events.length,1);
      final event=events.single;
      expect(event.utc.difference(start).inMilliseconds,closeTo(8100000,1000));
      expect(event.angle,angle);
      expect(event.retro,direction<0);
      expect(event.isReturn,isFalse);
      count++;
     }
    }
   }
  }
  expect(count,64);
 });
}
