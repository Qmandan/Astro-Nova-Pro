import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../lib/custom_bounds.dart';
import '../lib/classical.dart';

List<CustomBound> row()=>[
 const CustomBound('Jüpiter',6),const CustomBound('Venüs',14),
 const CustomBound('Merkür',21),const CustomBound('Mars',26),
 const CustomBound('Satürn',30)];
List<List<CustomBound>> rows()=>List.generate(12,(_)=>row());
void main(){
 test('Custom table handles boundaries and wrap',(){
  final t=CustomBounds('Test',rows());
  for(var s=0;s<12;s++){
   for(final x in [0.0,5.999]){expect(t.ruler(s*30+x),'Jüpiter');}
   expect(t.ruler(s*30+6.0),'Venüs');
   expect(t.ruler(s*30+14.0),'Merkür');
   expect(t.ruler(s*30+21.0),'Mars');
   expect(t.ruler(s*30+26.0),'Satürn');
   expect(t.ruler(s*30+0.5,boundary:BoundSignBoundary.firstDegreePreviousSign),'Satürn');
  }
  expect(t.ruler(360),'Jüpiter');
  expect(t.ruler(-0.5),'Satürn');
  expect(()=>t.ruler(double.nan),throwsArgumentError);
 });
 test('Reject invalid tables',(){
  expect(()=>CustomBounds('',rows()),throwsArgumentError);
  expect(()=>CustomBounds('Test',rows().take(11)),throwsArgumentError);
  for(final bad in [
   const CustomBound('Güneş',6),const CustomBound('Venüs',6),
   const CustomBound('Jüpiter',0),const CustomBound('Jüpiter',15),
   const CustomBound('Jüpiter',double.nan),const CustomBound('Jüpiter',31)]){
   final r=rows();r[0][0]=bad;
   expect(()=>CustomBounds('Test',r),throwsArgumentError);
  }
  final r=rows();r[0][4]=const CustomBound('Satürn',29);
  expect(()=>CustomBounds('Test',r),throwsArgumentError);
 });
 test('Custom table owns immutable copy',(){
  final r=rows();final t=CustomBounds('Test',r);
  r[0].clear();
  expect(t.ruler(0),'Jüpiter');
  expect(()=>t.signs[0].clear(),throwsUnsupportedError);
  expect(()=>t.signs.clear(),throwsUnsupportedError);
 });

 test('JSON roundtrip preserves every term and boundary convention',(){
  final original=CustomBounds('Özel tablo',rows());
  final restored=CustomBounds.fromJson(jsonDecode(jsonEncode(original.toJson())) as Map<String,dynamic>);
  expect(restored.toJson(),original.toJson());
  for(var d=0;d<360;d++){
   for(final b in BoundSignBoundary.values){
    expect(restored.ruler(d+0.5,boundary:b),original.ruler(d+0.5,boundary:b));
   }
  }
 });
 test('Reject unsupported version and malformed JSON fields',(){
  final t=CustomBounds('Test',rows());
  for(final bad in [
   {...t.toJson(),'version':2},
   {...t.toJson(),'name':42},
   {...t.toJson(),'signs':'invalid'},
   {...t.toJson(),'signs':[null]},
   {...t.toJson(),'signs':[[{'ruler':'Mars','end':'6'}]]},
  ]){
   expect(()=>CustomBounds.fromJson(bad),throwsFormatException);
  }
  expect(()=>CustomBounds.fromJson({...t.toJson(),'signs':[]}),throwsArgumentError);
 });
}
