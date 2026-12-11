import 'uranian_factor.dart';
import 'uranian_formula.dart';

/// Native speeds are degrees per ephemeris day. Solar arc uses the
/// progressed Sun speed, not the zero speed stored on directed charts.
double uranianCalendarSpeed(UranianLayer layer,double nativeSpeed){
 if(!nativeSpeed.isFinite)throw ArgumentError('Geçersiz hız');
 return switch(layer){
  UranianLayer.natal||UranianLayer.secondaryNatal=>0.0,
  UranianLayer.transit=>nativeSpeed,
  UranianLayer.progressed||UranianLayer.solarArc=>nativeSpeed/365.2422,
 };
}
double uranianEquationSpeed(UranianFormula formula,Map<String,double> calendarSpeeds,{String? targetFactorId}){
 final terms=formula.canonicalTerms;
 if(targetFactorId!=null){
  if(targetFactorId.trim().isEmpty)throw ArgumentError('Geçersiz hedef');
  terms.update(targetFactorId,(v)=>v-1,ifAbsent:()=>-1);
  terms.removeWhere((k,v)=>v==0);
 }
 if(terms.isEmpty)throw ArgumentError('Özdeşlik denklemi');
 var sum=0.0;
 for(final e in terms.entries){
  final v=calendarSpeeds[e.key];
  if(v==null||!v.isFinite)throw StateError('Eksik veya geçersiz hız: ${e.key}');
  sum+=e.value*v;
 }
 if(!sum.isFinite)throw StateError('Geçersiz denklem hızı');
 return sum;
}
