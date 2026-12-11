import 'dart:convert';
import 'midpoints.dart';

/// Stable factor IDs must include the chart layer and body identity.
class FormulaTerm {
 final String factorId;
 final int coefficient;
 const FormulaTerm(this.factorId,this.coefficient);
}

/// Integer linear longitude expressions. Midpoint axes are represented
/// by doubled equations, not by dividing a wrapped longitude.
class UranianFormula {
 final String name;
 final List<FormulaTerm> terms;
 final double dial,orb;
 UranianFormula(this.name,List<FormulaTerm> terms,{this.dial=90,this.orb=1}):terms=List.unmodifiable(terms){
  if(name.trim().isEmpty||terms.isEmpty||terms.any((t)=>t.factorId.trim().isEmpty||t.coefficient==0||t.coefficient.abs()>100))throw ArgumentError('Geçersiz formül');
  if(!const [11.25,22.5,45.0,90.0,180.0,360.0].contains(dial)||!orb.isFinite||orb<0||orb>dial/2)throw ArgumentError('Geçersiz kadran veya orb');
  if(canonicalTerms.isEmpty)throw ArgumentError('Özdeşlik formülü');
 }
 Map<String,int> get canonicalTerms {
  final out=<String,int>{};
  for(final t in terms){out.update(t.factorId,(v)=>v+t.coefficient,ifAbsent:()=>t.coefficient);}
  out.removeWhere((k,v)=>v==0);
  return out;
 }
 double longitude(Map<String,double> positions){
  var sum=0.0;
  for(final e in canonicalTerms.entries){
   final value=positions[e.key];
   if(value==null||!value.isFinite)throw StateError('Eksik veya geçersiz gösterge: ${e.key}');
   sum+=e.value*normalize(value,360);
  }
  if(!sum.isFinite)throw StateError('Geçersiz formül sonucu');
  return normalize(sum,360);
 }
 double distance(Map<String,double> positions,double target){
  if(!target.isFinite)throw ArgumentError('Geçersiz hedef');
  return dialDistance(longitude(positions),target,dial);
 }
 bool matches(Map<String,double> positions,double target)=>distance(positions,target)<=orb;

 /// Canonical zero-residual equation identity. A global sign reversal
 /// preserves circular distance; coefficient scaling does not.
 String equationKey({String? targetFactorId}){
  final c=canonicalTerms;
  if(targetFactorId!=null){
   if(targetFactorId.trim().isEmpty)throw ArgumentError('Geçersiz hedef kimliği');
   c.update(targetFactorId,(v)=>v-1,ifAbsent:()=>-1);
   c.removeWhere((k,v)=>v==0);
  }
  if(c.isEmpty)throw ArgumentError('Özdeşlik denklemi');
  final keys=c.keys.toList()..sort();
  final sign=c[keys.first]!<0?-1:1;
  return jsonEncode([dial,orb,for(final k in keys)[k,c[k]!*sign]]);
 }

}
