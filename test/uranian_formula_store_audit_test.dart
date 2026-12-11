import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_presets.dart';
import '../lib/uranian_formula_store.dart';

void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('All presets and custom formulas survive serialization',(){
  final records=<SavedUranianFormula>[];
  for(final d in [22.5,45.0,90.0,180.0,360.0]){
   for(final o in [0.0,0.5,1.0,2.0]){
    for(final p in UranianPreset.values){
     final n=p==UranianPreset.contact?2:p==UranianPreset.midpointContact||p==UranianPreset.reflection?3:4;
     records.add(SavedUranianFormula(id:'${records.length}',name:'Türkçe ${p.name}',dial:d,orb:o,preset:p,factors:['natal:A','transit:B','arc:C','progressed:D'].take(n).toList()));
    }
    records.add(SavedUranianFormula(id:'${records.length}',name:'Özel',dial:d,orb:o,terms:[const FormulaTerm('natal:A',2),const FormulaTerm('transit:B',-1)]));
   }
  }
  final raw=UranianFormulaStore.encode(records);
  final restored=UranianFormulaStore.decode(raw);
  expect(UranianFormulaStore.encode(restored),raw);
  final rng=Random(914);
  for(var i=0;i<records.length;i++){
   final a=records[i].build(),b=restored[i].build();
   expect(a.equationKey(),b.equationKey());
   for(var j=0;j<100;j++){
    final pos={for(final id in ['natal:A','transit:B','arc:C','progressed:D'])id:rng.nextDouble()*360};
    expect(a.distance(pos,0),b.distance(pos,0));
    expect(a.matches(pos,0),b.matches(pos,0));
   }
  }
 });
 test('Offline persistence and empty library',() async {
  SharedPreferences.setMockInitialValues({});
  expect(await UranianFormulaStore.load(),isEmpty);
  final a=SavedUranianFormula(id:'1',name:'Özel',dial:90,orb:1,terms:[const FormulaTerm('A',1)]);
  await UranianFormulaStore.save([a]);
  expect(UranianFormulaStore.encode(await UranianFormulaStore.load()),UranianFormulaStore.encode([a]));
  await UranianFormulaStore.save([]);
  expect(await UranianFormulaStore.load(),isEmpty);
 });
 test('Reject malformed, unsupported and duplicate records',(){
  final a=SavedUranianFormula(id:'1',name:'A',dial:90,orb:1,terms:[const FormulaTerm('A',1)]);
  expect(()=>UranianFormulaStore.encode([a,a]),throwsArgumentError);
  expect(()=>UranianFormulaStore.decode('{"version":2,"records":[]}'),throwsFormatException);
  expect(()=>UranianFormulaStore.decode('not json'),throwsFormatException);
  expect(()=>SavedUranianFormula(id:'2',name:'X',dial:90,orb:1,preset:UranianPreset.contact,factors:['A','B'],terms:[const FormulaTerm('A',1)]),throwsArgumentError);
 });
}
