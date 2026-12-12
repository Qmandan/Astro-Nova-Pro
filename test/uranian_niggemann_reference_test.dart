import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/midpoints.dart';
import '../lib/uranian_formula.dart';

void main(){
 // Niggemann/Wagner, The Uranian System of Astrology, printed pp. VIII, X–XI.
 test('Published exact half sum and difference picture',(){
  const p={'sun':230.0,'mars':156.0,'jupiter':193.0};
  final sum=UranianFormula('Sum',[const FormulaTerm('sun',1),const FormulaTerm('mars',1),const FormulaTerm('jupiter',-2)],dial:360,orb:0);
  final difference=UranianFormula('Difference',[const FormulaTerm('sun',1),const FormulaTerm('mars',1),const FormulaTerm('jupiter',-1)],dial:360,orb:0);
  expect(sum.distance(p,0),0);
  expect(difference.longitude(p),193);
 });
 test('Published direct and indirect midpoint pair pictures',(){
  Midpoint pair(double a,double b)=>midpoints([Planet('a',a,0),Planet('b',b,0)]).single;
  final a=pair(324,227),b=pair(346,207);
  expect(a.longitude,275.5);
  expect(b.longitude,276.5);
  expect(midpointPairHits([a,b],dial:90,orb:1).single.orb,1);
  final c=pair(137,54),d=pair(76,27);
  expect(c.longitude,95.5);
  expect(d.longitude,51.5);
  expect(midpointPairHits([c,d],dial:45,orb:1).single.orb,1);
  expect(midpointPairHits([c,d],dial:90,orb:1),isEmpty);
 });
}
