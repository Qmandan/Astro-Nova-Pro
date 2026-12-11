import 'uranian_formula.dart';
import 'uranian_continuous_longitude.dart';
import 'uranian_equation_speed.dart';
import 'uranian_automatic_contacts.dart';

/// Bounds apply to the entire equation, not individual factors.
AutomaticUranianContacts scanUranianFormula(DateTime start,DateTime end,
 UranianFormula formula,String? targetFactorId,
 Map<String,double> Function(DateTime) positions,
 Map<String,double> Function(DateTime) speeds,
 {required double speedBound,required double accelerationBound,double speedErrorBound=0.00001,int budget=200000}){
 formula.equationKey(targetFactorId:targetFactorId);
 final terms=formula.canonicalTerms;
 if(targetFactorId!=null)terms.update(targetFactorId,(v)=>v-1,ifAbsent:()=>-1);
 terms.removeWhere((k,v)=>v==0);
 final lift=ContinuousLongitude(start,end,(t){
  final p=positions(t);
  var sum=0.0;
  for(final e in terms.entries){
   final x=p[e.key];
   if(x==null||!x.isFinite)throw StateError('Missing factor: ${e.key}');
   sum+=e.value*x;
  }
  return sum;
 },speedBound:speedBound);
 return automaticUranianContacts(start,end,lift.at,(t)=>uranianEquationSpeed(formula,speeds(t),targetFactorId:targetFactorId),
 dial:formula.dial,orb:formula.orb,accelerationBound:accelerationBound,speedErrorBound:speedErrorBound,budget:budget);
}
