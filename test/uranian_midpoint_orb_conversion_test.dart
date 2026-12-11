import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/midpoints.dart';
import '../lib/uranian_formula.dart';

void main(){
 test('Doubled midpoint residual uses min(360,2*dial)',(){
  final rng=Random(821);
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final period=min(360.0,2*dial);
   for(var i=0;i<1200;i++){
    final a=rng.nextInt(21600)/60,b=rng.nextInt(21600)/60,c=rng.nextInt(21600)/60;
    final p=Planet('A',a,0),q=Planet('B',b,0),r=Planet('C',c,0);
    final m=midpoints([q,r]).single;
    final actual=min(dialDistance(a,m.longitude,dial),dialDistance(a,m.opposite,dial));
    final f=UranianFormula('midpoint',[const FormulaTerm('A',2),const FormulaTerm('B',-1),const FormulaTerm('C',-1)],dial:period,orb:2);
    final positions={'A':a,'B':b,'C':c};
    expect(f.distance(positions,0)/2,closeTo(actual,1e-9));
    for(final orb in [0.0,0.5,1.0,2.0]){
     if((actual-orb).abs()<1e-8)continue;
     expect(midpointHits([p],[m],dial:dial,orb:orb).isNotEmpty,f.distance(positions,0)<=2*orb);
    }
   }
  }
 });
 test('Exact inclusive boundaries on both midpoint axes',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final f=UranianFormula('midpoint',[const FormulaTerm('A',2),const FormulaTerm('B',-1),const FormulaTerm('C',-1)],dial:min(360.0,2*dial),orb:2);
   for(final a in [0.0,1.0,359.0,180.0,181.0,179.0]){
    expect(f.matches({'A':a,'B':350,'C':10},0),isTrue);
   }
   expect(f.matches({'A':1.001,'B':350,'C':10},0),isFalse);
  }
 });
}
