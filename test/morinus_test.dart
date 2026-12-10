import 'package:flutter_test/flutter_test.dart';
import '../lib/primary_directions.dart';
void main(){
 test('Equatorial hour-angle projection',(){
 for(final h in [-90.0,0.0,45.0,180.0,360.0]){
 expect(circlePhase(h,20,38,MundaneMethod.morinus),norm(h));
 expect(circleHours(h,20,38,MundaneMethod.morinus),[norm(h)]);
 }
 });
 test('Celestial pole undefined',(){expect(circlePhase(20,90,38,MundaneMethod.morinus),isNull);});
}
