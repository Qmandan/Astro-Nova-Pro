import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/custom_bounds.dart';
import '../lib/bound_comparison.dart';

CustomBounds table(String name)=>CustomBounds(name,List.generate(12,(_)=>const [
 CustomBound('Satürn',6),CustomBound('Venüs',14),CustomBound('Merkür',21),
 CustomBound('Mars',26),CustomBound('Jüpiter',30)]));
void main(){
 test('Built-in and custom rows remain distinct even with identical names',(){
  final rows=compareAllBounds(0.5,day:true,profiles:[BoundProfile.solarFirePtolemaic],tables:[table('solarFirePtolemaic')]);
  expect(rows.length,2);
  expect(rows.first.profile,BoundProfile.solarFirePtolemaic);
  expect(rows.last.profile,isNull);
  expect(rows.first.ruler,'Jüpiter');
  expect(rows.last.ruler,'Satürn');
  final expected=Map<String,int>.of(rows.first.scores);
  expected['Jüpiter']=expected['Jüpiter']!-2;
  expected['Satürn']=expected['Satürn']!+2;
  expect(rows.last.scores,expected);
  expect(()=>rows.clear(),throwsUnsupportedError);
  expect(()=>rows.last.scores.clear(),throwsUnsupportedError);
 });
 test('Mixed comparison respects boundaries and rejects duplicate custom names',(){
  final rows=compareAllBounds(0.5,day:false,profiles:[BoundProfile.solarFirePtolemaic],tables:[table('A')],boundary:BoundSignBoundary.firstDegreePreviousSign);
  expect(rows.first.ruler,'Satürn');
  expect(rows.last.ruler,'Jüpiter');
  expect(()=>compareAllBounds(0,day:true,tables:[table('A'),table('A')]),throwsArgumentError);
  expect(()=>compareAllBounds(double.nan,day:true),throwsArgumentError);
 });
}
