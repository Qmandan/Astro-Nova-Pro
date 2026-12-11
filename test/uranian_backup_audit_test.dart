import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_formula_store.dart';

SavedUranianFormula record(String id,{String group='Genel',double orb=1})=>SavedUranianFormula(id:id,name:'Formül $id',group:group,dial:90,orb:orb,terms:[const FormulaTerm('A',2),const FormulaTerm('B',-1)]);

void main(){
 test('Legacy records migrate to default group',(){
  final old=record('a').toJson()..remove('group');
  final r=UranianFormulaStore.decode(jsonEncode({'version':1,'records':[old]})).single;
  expect(r.group,'Genel');
  expect(r.build().longitude({'A':40,'B':10}),70);
 });
 test('Group names and settings survive roundtrip',(){
  final records=[record('a',group:'Hamburg'),record('b',group:'Kişisel araştırma',orb:0.5)];
  expect(UranianFormulaStore.decode(UranianFormulaStore.encode(records)).map((r)=>r.group),['Hamburg','Kişisel araştırma']);
  expect(UranianFormulaStore.encode(UranianFormulaStore.decode(UranianFormulaStore.encode(records))),UranianFormulaStore.encode(records));
 });
 test('Merge preserves originals and reserves incoming identities',(){
  final existing=[record('a'),record('b')];
  final incoming=[record('a',group:'Ebertin',orb:2),record('a-import-1'),record('b')];
  final merged=UranianFormulaStore.merge(existing,UranianFormulaStore.encode(incoming));
  expect(merged.map((r)=>r.id),['a','b','a-import-2','a-import-1']);
  expect(merged[2].group,'Ebertin');
  expect(merged[2].orb,2);
  expect(merged[2].build().equationKey(),incoming.first.build().equationKey());
  expect(UranianFormulaStore.encode(merged.take(2).toList()),UranianFormulaStore.encode(existing));
  expect(UranianFormulaStore.merge(existing,UranianFormulaStore.encode(existing)).length,2);
 });
 test('Malformed backup cannot modify original list',(){
  final existing=[record('a')];
  final before=UranianFormulaStore.encode(existing);
  expect(()=>UranianFormulaStore.merge(existing,'invalid'),throwsFormatException);
  expect(UranianFormulaStore.encode(existing),before);
 });
}
