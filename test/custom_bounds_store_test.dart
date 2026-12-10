import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/custom_bounds.dart';
import '../lib/custom_bounds_store.dart';

CustomBounds table(String name)=>CustomBounds(name,List.generate(12,(_)=>const [
 CustomBound('Jüpiter',6),CustomBound('Venüs',14),CustomBound('Merkür',21),
 CustomBound('Mars',26),CustomBound('Satürn',30)]));
void main(){
 late Directory dir;
 late File file;
 setUp(() async {dir=await Directory.systemTemp.createTemp('bounds-test-');file=File('${dir.path}/data/bounds.json');});
 tearDown(() async {await dir.delete(recursive:true);});
 test('Missing archive, persistent roundtrip and replacement',() async {
  final store=CustomBoundsStore(file);
  expect(await store.load(),isEmpty);
  final a=table('A'),b=table('B');
  await store.save([a,b]);
  expect((await CustomBoundsStore(file).load()).map((t)=>t.toJson()).toList(),[a.toJson(),b.toJson()]);
  await store.save([b]);
  expect((await store.load()).single.name,'B');
  await store.save([]);
  expect(await store.load(),isEmpty);
 });
 test('Duplicate names rejected without replacing saved archive',() async {
  final store=CustomBoundsStore(file);
  await store.save([table('A')]);
  await expectLater(store.save([table('B'),table('B')]),throwsArgumentError);
  expect((await store.load()).single.name,'A');
 });
 test('Malformed archive is reported, not silently discarded',() async {
  await file.parent.create(recursive:true);
  await file.writeAsString('{"version":2,"tables":[]}');
  await expectLater(CustomBoundsStore(file).load(),throwsFormatException);
  expect(await file.readAsString(),'{"version":2,"tables":[]}');
 });

 test('Concurrent saves preserve invocation order',() async {
  final store=CustomBoundsStore(file);
  await Future.wait([store.save([table('A')]),store.save([table('B')]),store.save([table('C')])]);
  expect((await store.load()).single.name,'C');
 });
}
