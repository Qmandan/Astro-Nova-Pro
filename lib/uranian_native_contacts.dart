import 'predictive.dart';
import 'uranian_factor.dart';
import 'uranian_formula.dart';
import 'uranian_layers.dart';
import 'uranian_layer_catalog.dart';
import 'uranian_native_speed.dart';
import 'uranian_formula_contacts.dart';
import 'uranian_automatic_contacts.dart';

AutomaticUranianContacts scanNativeUranianFormula(Predictive engine,DateTime birth,DateTime start,DateTime end,String path,UranianFormula formula,String? targetFactorId,{required double speedBound,required double accelerationBound,double speedErrorBound=0.00001,int budget=200000}){
 final terms=formula.canonicalTerms;
 if(targetFactorId!=null)terms.update(targetFactorId,(v)=>v-1,ifAbsent:()=>-1);
 terms.removeWhere((k,v)=>v==0);
 if(terms.isEmpty)throw ArgumentError('Identity equation');
 final ids=terms.keys.map(UranianFactorId.parse).toList();
 final layers=ids.map((i)=>i.layer).toSet();
 final hamburg=ids.where((i)=>i.kind==UranianFactorKind.hamburg).map((i)=>i.catalogId).toSet();
 final asteroids=ids.where((i)=>i.kind==UranianFactorKind.asteroid).map((i)=>int.parse(i.catalogId)).toSet();
 Map<String,double> positions(DateTime t){
  final p=uranianFactorPositions([
   ...calculateUranianLayers(engine,birth,t,layers),
   ...calculateUranianCatalogLayers(engine,birth,t,layers,path,hamburg:hamburg,asteroids:asteroids)
  ]);
  return {for(final id in ids)id.key:p[id.key]??(throw StateError('Missing factor: ${id.key}'))};
 }
 return scanUranianFormula(start,end,formula,targetFactorId,positions,
 (t)=>nativeUranianSpeeds(engine,birth,t,ids,path),speedBound:speedBound,accelerationBound:accelerationBound,speedErrorBound:speedErrorBound,budget:budget);
}
