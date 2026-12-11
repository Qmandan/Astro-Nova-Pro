import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_formula.dart';

void main(){
 test('Independent integer arcminute reference across five dials',(){
  final random=Random(4821);
  const dials=[1350,2700,5400,10800,21600];
  const coefficients=[[1,1,-1],[2,-1,0],[1,1,-2],[3,-2,1],[-1,-1,1]];
  for(final c in coefficients){
   for(var i=0;i<240;i++){
    final p=List.generate(3,(_)=>random.nextInt(86401)-43200);
    final target=random.nextInt(86401)-43200;
    final sum=c[0]*p[0]+c[1]*p[1]+c[2]*p[2];
    final positions={for(var j=0;j<3;j++)'$j':p[j]/60};
    for(final d in dials){
     final f=UranianFormula('test',[for(var j=0;j<3;j++)if(c[j]!=0)FormulaTerm('$j',c[j])],dial:d/60,orb:1);
     final residual=(sum-target)%d;
     final expected=min(residual,d-residual)/60;
     expect(f.longitude(positions),closeTo((sum%21600)/60,0.00000001));
     expect(f.distance(positions,target/60),closeTo(expected,0.00000001));
     if((expected-1).abs()>0.000001)expect(f.matches(positions,target/60),expected<1);
    }
   }
  }
 });
 test('Inclusive orb boundaries and repeated factors',(){
  for(final d in [22.5,45.0,90.0,180.0,360.0]){
   final f=UranianFormula('reflection',[const FormulaTerm('A',1),const FormulaTerm('A',1),const FormulaTerm('B',-1)],dial:d);
   final p={'A':359.0,'B':358.0};
   expect(f.longitude(p),0);
   expect(f.matches(p,1),isTrue);
   expect(f.matches(p,-1),isTrue);
   expect(f.matches(p,1.0001),isFalse);
   expect(f.matches(p,d-1),isTrue);
  }
 });
 test('Missing data, invalid inputs and cancelled identity',(){
  final f=UranianFormula('x',[const FormulaTerm('A',1)]);
  expect(()=>f.longitude({}),throwsStateError);
  expect(()=>f.longitude({'A':double.nan}),throwsStateError);
  expect(()=>f.distance({'A':1},double.infinity),throwsArgumentError);
  expect(()=>UranianFormula('x',[const FormulaTerm('A',1),const FormulaTerm('A',-1)]),throwsArgumentError);
  expect(()=>UranianFormula('x',[const FormulaTerm('A',1)],dial:30),throwsArgumentError);
  expect(()=>UranianFormula('x',[const FormulaTerm('A',1)],orb:-1),throwsArgumentError);
 });
}
