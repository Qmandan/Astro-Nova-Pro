import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/ephemeris.dart';
void main(){
 test('Mutual domicile reception in Aries and Libra',(){
  final rows=receptionCandidates([Planet('Venüs',5,1),Planet('Mars',185,1)],day:true);
  final a=rows.singleWhere((r)=>r.guest=='Venüs'&&r.host=='Mars');
  expect(a.dignities,contains(ReceptionDignity.domicile));
  expect(isMutualReception(a,rows),isTrue);
 });
 test('No self reception or absent hosts',(){
  expect(receptionCandidates([Planet('Mars',5,1)],day:true),isEmpty);
 });
 test('Exaltation reception direction',(){
  final rows=receptionCandidates([Planet('Ay',5,1),Planet('Güneş',35,1)],day:true);
  expect(rows.singleWhere((r)=>r.guest=='Ay'&&r.host=='Güneş').dignities,contains(ReceptionDignity.exaltation));
 });
}
