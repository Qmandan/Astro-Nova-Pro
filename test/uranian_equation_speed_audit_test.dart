import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_equation_speed.dart';
void main(){
 test('Calendar time scale matches existing predictive engine',(){
  for(final v in [-13.0,-1.0,0.0,1.0,13.0]){
   expect(uranianCalendarSpeed(UranianLayer.natal,v),0);
   expect(uranianCalendarSpeed(UranianLayer.secondaryNatal,v),0);
   expect(uranianCalendarSpeed(UranianLayer.transit,v),v);
   expect(uranianCalendarSpeed(UranianLayer.progressed,v)*365.2422,closeTo(v,1e-12));
   expect(uranianCalendarSpeed(UranianLayer.solarArc,v)*365.2422,closeTo(v,1e-12));
  }
 });
 test('Equation speed can reverse without any retrograde body',(){
  final f=UranianFormula('A+B-C',[const FormulaTerm('A',1),const FormulaTerm('B',1),const FormulaTerm('C',-1)]);
  for(final v in [0.5,0.6,0.7]){
   expect(uranianEquationSpeed(f,{'A':1.2,'B':0.3,'C':0.9,'D':v},targetFactorId:'D'),closeTo(0.6-v,1e-12));
  }
  expect(()=>uranianEquationSpeed(f,{'A':1}),throwsStateError);
  expect(()=>uranianEquationSpeed(f,{'A':1,'B':double.nan,'C':1}),throwsStateError);
 });
 test('Repeated terms cancel before speed lookup',(){
  final f=UranianFormula('2A-A+B',[const FormulaTerm('A',2),const FormulaTerm('A',-1),const FormulaTerm('B',1)]);
  expect(uranianEquationSpeed(f,{'B':3},targetFactorId:'A'),3);
 });
}
