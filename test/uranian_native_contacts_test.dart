import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_native_contacts.dart';
void main(){
 test('Native transit Sun crossing natal Sun',(){
  final engine=Predictive(Ephemeris(),38.42,27.14,'P');
  final birth=DateTime.utc(2000,4,10);
  final a=DateTime.utc(2024,4,5),b=DateTime.utc(2024,4,15);
  final moving=UranianFactorId(UranianLayer.transit,UranianFactorKind.planet,'Güneş').key;
  final fixed=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'Güneş').key;
  final natal=engine.at(birth).planets.singleWhere((p)=>p.name=='Güneş').longitude;
  double residual(DateTime t)=>signed(engine.at(t).planets.singleWhere((p)=>p.name=='Güneş').longitude-natal);
  var lo=a,hi=b;
  expect(residual(lo),lessThan(0));expect(residual(hi),greaterThan(0));
  while(hi.difference(lo).inMicroseconds>100000){
   final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
   if(residual(m)<0){lo=m;}else{hi=m;}
  }
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final r=scanNativeUranianFormula(engine,birth,a,b,'',UranianFormula('Sun return',[FormulaTerm(moving,1)],dial:dial,orb:0),fixed,speedBound:2,accelerationBound:1);
   expect(r.contacts.length,1);
   expect(r.contacts.single.utc.difference(hi).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
   expect(r.certified,isFalse);
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
