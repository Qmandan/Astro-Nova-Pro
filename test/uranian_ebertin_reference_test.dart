import 'package:flutter_test/flutter_test.dart';
import '../lib/midpoints.dart';

void main(){
 // Reinhold Ebertin, Applied Cosmobiology, 4th ed., printed p. 10
 // (PDF page 17): 10 Leo -> 40; 25 Pisces -> 85.
 test('Ebertin published 90-degree dial conversions',(){
  expect(normalize(120+10,90),40);
  expect(normalize(330+25,90),85);
  expect(dialDistance(130,355,90),45);
 });
}
