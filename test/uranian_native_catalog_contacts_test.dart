import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_native_contacts.dart';
import '../lib/uranian_layer_catalog.dart';
import '../lib/uranian_layers.dart';

void main(){
 test('Native Hamburg asteroid and personal point contact equations',(){
  final engine=Predictive(Ephemeris(),38.42,27.14,'P');
  final birth=DateTime.utc(2000,4,10);
  final epoch=DateTime.utc(2024,4,1);
  final path=Platform.environment['ASTRO_EPHE_PATH']??'';
  final target=UranianFactorId(UranianLayer.natal,UranianFactorKind.personalPoint,'Aries').key;
  final sun=UranianFactorId(UranianLayer.transit,UranianFactorKind.planet,'Güneş').key;
  for(final (kind,name) in [(UranianFactorKind.hamburg,'Cupido'),(UranianFactorKind.asteroid,'1'),(UranianFactorKind.personalPoint,'MC')]){
   final fixed=UranianFactorId(UranianLayer.natal,kind,name).key;
   final factors=[...calculateUranianLayers(engine,birth,epoch,{UranianLayer.natal}),...calculateUranianCatalogLayers(engine,birth,epoch,{UranianLayer.natal},path,hamburg:kind==UranianFactorKind.hamburg?{name}:<String>{},asteroids:kind==UranianFactorKind.asteroid?{int.parse(name)}:<int>{})];
   final lon=uranianFactorPositions(factors)[fixed]!;
   // Locate a real conjunction before testing every dial.
   double raw(DateTime t)=>signed(engine.at(t).planets.singleWhere((p)=>p.name=='Güneş').longitude-lon);
   var a=epoch;
   while(!(raw(a)< -0.5&&raw(a.add(const Duration(days:3)))>0.5)){
    a=a.add(const Duration(days:1));
    if(a.difference(epoch).inDays>370)throw StateError('No reference conjunction');
   }
   final b=a.add(const Duration(days:3));
   for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
    final expected=<DateTime>[];
    final x=raw(a),y=raw(b);
    for(final offset in [-0.5,0.0,0.5]){
     for(var k=((x-offset)/dial).ceil();k<=((y-offset)/dial).floor();k++){
      final level=k*dial+offset;
      var lo=a,hi=b;
      while(hi.difference(lo).inMicroseconds>100000){
       final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
       if(raw(m)<level){lo=m;}else{hi=m;}
      }
      expected.add(hi);
     }
    }
    expected.sort();
    expect(expected.length,greaterThanOrEqualTo(3));
    final r=scanNativeUranianFormula(engine,birth,a,b,path,UranianFormula('Catalog equation',[FormulaTerm(sun,1),FormulaTerm(fixed,-1)],dial:dial,orb:0.5),target,speedBound:2,accelerationBound:1);
    expect(r.contacts.length,expected.length);
    for(var i=0;i<expected.length;i++){
     expect(r.contacts[i].utc.difference(expected[i]).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
    }
    print('CATALOG_CONTACT $name dial=$dial count=${expected.length}');
   }
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:5)));
}
