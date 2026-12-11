import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/uranian_layers_panel.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_contacts.dart';

void main(){
 test('Native background worker finds transit Sun crossing natal Sun',() async {
  final birth=DateTime.utc(1980,1,1,12);
  final start=DateTime.utc(2024,1,1).subtract(const Duration(days:3));
  final end=start.add(const Duration(days:7));
  final natal=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'Güneş').key;
  final transit=UranianFactorId(UranianLayer.transit,UranianFactorKind.planet,'Güneş').key;
  final formula=UranianFormula('Solar contact',[FormulaTerm(transit,1)],dial:360,orb:0);
  final result=await runUranianScanWorker(birth,start,end,38.42,27.14,'P',const EngineSettings(),Platform.environment['ASTRO_EPHE_PATH']??'',formula,natal,2,1);
  expect(result.contacts.length,1);
  final contact=result.contacts.single;
  expect(contact.kind,UranianContactKind.exact);
  expect(contact.utc.isUtc,isTrue);
  final engine=Ephemeris();
  final a=engine.calculate(birth,38.42,27.14,'P').planets.first.longitude;
  final b=engine.calculate(contact.utc,38.42,27.14,'P').planets.first.longitude;
  expect(((b-a+540)%360-180).abs(),lessThan(0.0001));
  expect(result.certified,isFalse);
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:2)));
}
