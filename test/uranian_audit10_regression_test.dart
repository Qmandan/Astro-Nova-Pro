import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_presets.dart';
import '../lib/midpoints.dart';
import '../lib/graph_ephemeris.dart';

void main(){
 test('Physical midpoint orb is half the equation residual on all six dials',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final f=buildUranianPreset(UranianPreset.midpointContact,['a','b','c'],dial:dial,orb:1);
   expect(f.orb,2);
   expect(f.distance({'a':11,'b':5,'c':15},0)/2,1);
   expect(f.matches({'a':11,'b':5,'c':15},0),isTrue);
   expect(f.matches({'a':11.01,'b':5,'c':15},0),isFalse);
  }
 });
 test('Niggemann progressed sum and midpoint tolerances agree',(){
  final f=buildUranianPreset(UranianPreset.midpointContact,['a','b','c'],orb:0.025);
  expect(f.orb,0.05);
  expect(f.distance({'a':10.02,'b':5,'c':15},0)/2,closeTo(0.02,1e-9));
  expect(f.matches({'a':10.03,'b':5,'c':15},0),isFalse);
 });
 test('Equivalent midpoint axis avoids false half-turn on folded graph',(){
  for(final dial in [30,45,60,90,180]){
   const a=89.9,b=270.1;
   final adjusted=normalize(b+180,360);
   expect(dialDistance(a,adjusted,360),closeTo(0.2,1e-9));
   final segments=dialSegments(a,adjusted,dial);
   final length=segments.fold<double>(0,(sum,s)=>sum+(s[3]-s[1]).abs());
   expect(length,closeTo(0.2,1e-9));
  }
 });
}
