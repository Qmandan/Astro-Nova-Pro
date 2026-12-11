import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_formula.dart';

void main(){
 UranianFormula f(List<FormulaTerm> t,{double dial=90,double orb=1})=>UranianFormula('test',t,dial:dial,orb:orb);
 test('Equivalent rearrangements across all dials',(){
  for(final d in [22.5,45.0,90.0,180.0,360.0]){
   for(final o in [0.0,0.5,1.0,2.0]){
    final a=f([const FormulaTerm('A',1),const FormulaTerm('B',1),const FormulaTerm('C',-1)],dial:d,orb:o);
    final b=f([const FormulaTerm('D',1),const FormulaTerm('C',1),const FormulaTerm('B',-1)],dial:d,orb:o);
    final c=f([const FormulaTerm('B',1),const FormulaTerm('A',1),const FormulaTerm('D',-1),const FormulaTerm('C',-1)],dial:d,orb:o);
    expect(a.equationKey(targetFactorId:'D'),b.equationKey(targetFactorId:'A'));
    expect(a.equationKey(targetFactorId:'D'),c.equationKey());
   }
  }
 });
 test('Preserve scale, layer, orb and dial',(){
  final a=f([const FormulaTerm('natal:A',1),const FormulaTerm('B',-1)]);
  final b=f([const FormulaTerm('natal:A',2),const FormulaTerm('B',-2)]);
  expect(a.equationKey(),isNot(b.equationKey()));
  expect(a.matches({'natal:A':45,'B':0},0),isFalse);
  expect(b.matches({'natal:A':45,'B':0},0),isTrue);
  expect(a.equationKey(),isNot(f(a.terms,dial:45).equationKey()));
  expect(a.equationKey(),isNot(f(a.terms,orb:0.5).equationKey()));
  expect(a.equationKey(),isNot(f([const FormulaTerm('transit:A',1),const FormulaTerm('B',-1)]).equationKey()));
 });
 test('Repeated terms and cancellation',(){
  final a=f([const FormulaTerm('A',1),const FormulaTerm('A',1),const FormulaTerm('B',-1)]);
  final b=f([const FormulaTerm('A',2),const FormulaTerm('B',-1),const FormulaTerm('C',1),const FormulaTerm('C',-1)]);
  expect(a.equationKey(),b.equationKey());
  expect(()=>f([const FormulaTerm('A',1)]).equationKey(targetFactorId:'A'),throwsArgumentError);
 });
}
