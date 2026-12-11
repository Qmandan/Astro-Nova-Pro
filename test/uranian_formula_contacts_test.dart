import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_formula_contacts.dart';
void main(){
 final a=DateTime.utc(2024),b=a.add(const Duration(days:2));
 double d(DateTime t)=>t.difference(a).inMicroseconds/86400000000;
 test('Wrapped moving factors, signed coefficients and target',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final f=UranianFormula('A+B-C=D',[const FormulaTerm('A',1),const FormulaTerm('B',1),const FormulaTerm('C',-1)],dial:dial,orb:0);
   final r=scanUranianFormula(a,b,f,'D',(t)=>{'A':(359+2*d(t))%360,'B':(2+d(t))%360,'C':1.0,'D':2.0},(_)=>{'A':2.0,'B':1.0,'C':0.0,'D':0.0},speedBound:4,accelerationBound:1);
   expect(r.contacts.length,1);
   expect(r.contacts.single.utc.difference(a.add(const Duration(hours:16))).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
   expect(r.certified,isFalse);
  }
 });
 test('Missing factor fails explicitly',(){
  final f=UranianFormula('A',[const FormulaTerm('A',1)],orb:0);
  expect(()=>scanUranianFormula(a,b,f,'B',(_)=>{'A':1.0},(_)=>{'A':1.0},speedBound:2,accelerationBound:1),throwsStateError);
 });
}
