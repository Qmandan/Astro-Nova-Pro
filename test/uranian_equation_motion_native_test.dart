import 'dart:io';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_layers.dart';
import '../lib/uranian_layer_catalog.dart';
import '../lib/uranian_native_speed.dart';
import '../lib/uranian_equation_speed.dart';
import '../lib/uranian_formula.dart';

void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Mixed layer equation motion agrees with independent longitude differences',(){
  final birth=DateTime.utc(1980,1,1,12);
  final start=DateTime.utc(2024,1,1);
  final layers={UranianLayer.natal,UranianLayer.transit,UranianLayer.progressed,UranianLayer.solarArc};
  for(final mode in LunarNodeMode.values){
   final engine=Predictive(Ephemeris(),38.42,27.14,'P',settings:EngineSettings(nodeMode:mode));
   List<UranianFactor> factors(DateTime t)=>[
    ...calculateUranianLayers(engine,birth,t,layers),
    ...calculateUranianCatalogLayers(engine,birth,t,layers,path!,hamburg:{'Cupido','Hades'},asteroids:{1,2})
   ];
   final ids=factors(start).map((f)=>f.id).toList();
   String key(UranianLayer layer,UranianFactorKind kind,String name)=>ids.singleWhere((i)=>i.layer==layer&&i.kind==kind&&i.catalogId==name).key;
   const tr=UranianLayer.transit,pr=UranianLayer.progressed,sa=UranianLayer.solarArc,na=UranianLayer.natal;
   const p=UranianFactorKind.planet,h=UranianFactorKind.hamburg,a=UranianFactorKind.asteroid;
   final formulas=[
    UranianFormula('Planet picture',[FormulaTerm(key(tr,p,'Merkür'),1),FormulaTerm(key(tr,p,'Venüs'),1),FormulaTerm(key(pr,p,'Ay'),-1),FormulaTerm(key(na,p,'Güneş'),-1)]),
    UranianFormula('Catalog picture',[FormulaTerm(key(tr,h,'Cupido'),1),FormulaTerm(key(tr,a,'1'),1),FormulaTerm(key(sa,h,'Hades'),-1),FormulaTerm(key(pr,a,'2'),-1)]),
    UranianFormula('Node picture',[FormulaTerm(key(tr,p,'Kuzey Ay Düğümü'),1),FormulaTerm(key(pr,p,'Kuzey Ay Düğümü'),-1),FormulaTerm(key(sa,p,'Güneş'),-1)])
   ];
   final requested=ids.where((i)=>formulas.any((f)=>f.canonicalTerms.containsKey(i.key))).toList();
   final maxima=<String,double>{},previous=<String,double>{};
   final reversals=<String,int>{};
   for(var i=0;i<=720;i++){
    final t=start.add(Duration(hours:i));
    final speeds=nativeUranianSpeeds(engine,birth,t,requested,path!);
    final before=uranianFactorPositions(factors(t.subtract(const Duration(minutes:5))));
    final after=uranianFactorPositions(factors(t.add(const Duration(minutes:5))));
    for(final f in formulas){
     final v=uranianEquationSpeed(f,speeds);
     final reference=signed(f.longitude(after)-f.longitude(before))*144;
     final error=(v-reference).abs();
     expect(error,lessThan(0.005),reason:'${f.name} $mode $t');
     maxima[f.name]=math.max(maxima[f.name]??0.0,error);
     if((previous[f.name]??0)*v<0)reversals[f.name]=(reversals[f.name]??0)+1;
     previous[f.name]=v;
    }
   }
   for(final f in formulas){print('EQUATION_MOTION mode=$mode name=${f.name} maxError=${maxima[f.name]} sampledReversals=${reversals[f.name]??0}');}
  }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:10)));
}
