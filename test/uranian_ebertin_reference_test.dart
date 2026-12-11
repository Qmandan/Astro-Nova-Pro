import 'package:flutter_test/flutter_test.dart';
import '../lib/midpoints.dart';
import '../lib/ephemeris.dart';

void main(){
 // Reinhold Ebertin, Applied Cosmobiology, 4th ed., printed p. 10
 // (PDF page 17): 10 Leo -> 40; 25 Pisces -> 85.
 test('Ebertin published 90-degree dial conversions',(){
  expect(normalize(120+10,90),40);
  expect(normalize(330+25,90),85);
  expect(dialDistance(130,355,90),45);
 });

 // Applied Cosmobiology, printed pp. 25–26. Retain half-minute precision.
 test('Ebertin direct and indirect midpoint examples',(){
  final venus=Planet('Venus',176+24/60,0);
  final neptune=Planet('Neptune',117+30/60,0);
  final mercury=Planet('Mercury',149+2/60,0);
  final moon=Planet('Moon',342,0);
  final saturn=Planet('Saturn',223+45/60,0);
  final sun=Planet('Sun',155+9/60,0);
  final vn=midpoints([venus,neptune]).single;
  expect(vn.longitude,closeTo(146+57/60,1e-9));
  expect(midpointHits([mercury],[vn],orb:1.5),isEmpty);
  expect(midpointHits([mercury],[vn],orb:3).single.orb,closeTo(2+5/60,1e-9));
  final mm=midpoints([moon,mercury]).single;
  expect(mm.opposite,closeTo(245+31/60,1e-9));
  expect(midpointHits([sun],[mm],dial:90,orb:1.5).single.orb,closeTo(22/60,1e-9));
  final vs=midpoints([venus,saturn]).single;
  expect(vs.longitude,closeTo(200+4.5/60,1e-9));
  expect(midpointHits([sun],[vs],dial:45,orb:1.5).single.orb,closeTo(4.5/60,1e-9));
 });
}
