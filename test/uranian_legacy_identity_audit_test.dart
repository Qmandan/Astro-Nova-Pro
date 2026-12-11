import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_formula_store.dart';
import '../lib/uranian_formula_panel.dart';

void main(){
 testWidgets('Legacy formula resolves exact identity and preserves result',(tester) async {
  final sun=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'Sun').key;
  final moon=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'Moon').key;
  final old=SavedUranianFormula(id:'legacy',name:'Eski formül',dial:90,orb:1,terms:[const FormulaTerm('Sun',2),const FormulaTerm('Moon',-1)]);
  SharedPreferences.setMockInitialValues({UranianFormulaStore.key:UranianFormulaStore.encode([old])});
  await tester.binding.setSurfaceSize(const Size(1000,1800));
  addTearDown(()=>tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:UranianFormulaPanel(positions:{sun:40,moon:10},factorLabels:{sun:'Sun',moon:'Moon'},legacyIds:{'Sun':sun,'Moon':moon})))));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Özel Uranyen formül'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Kayıtlı formüller (1)'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Eski formül'));
  await tester.pumpAndSettle();
  expect(find.text('Hassas nokta: 70.000000°'),findsOneWidget);
  expect((await UranianFormulaStore.load()).single.terms.first.factorId,'Sun');
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
  final migrated=(await UranianFormulaStore.load()).single;
  expect(migrated.terms.map((t)=>t.factorId),[sun,moon]);
  expect(migrated.build().longitude({sun:40,moon:10}),old.build().longitude({'Sun':40,'Moon':10}));
  expect(tester.takeException(),isNull);
 });
 testWidgets('Unmapped legacy factor does not silently use available body',(tester) async {
  final old=SavedUranianFormula(id:'missing',name:'Eksik formül',dial:90,orb:1,terms:[const FormulaTerm('Unknown',1)]);
  SharedPreferences.setMockInitialValues({UranianFormulaStore.key:UranianFormulaStore.encode([old])});
  await tester.binding.setSurfaceSize(const Size(1000,1800));
  addTearDown(()=>tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home:Scaffold(body:SingleChildScrollView(child:UranianFormulaPanel(positions:{'A':40})))));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Özel Uranyen formül'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Kayıtlı formüller (1)'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Eksik formül'));
  await tester.pumpAndSettle();
  expect(find.textContaining('Eksik veya geçersiz gösterge: Unknown'),findsOneWidget);
  expect(find.textContaining('Hassas nokta:'),findsNothing);
  expect(tester.takeException(),isNull);
 });
}
