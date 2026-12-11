import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_contacts.dart';

void main(){
 final a=DateTime.utc(2024), b=a.add(const Duration(days:2));
 double day(DateTime t)=>t.difference(a).inMicroseconds/86400000000;
 test('Ingress exact egress in direct and retrograde motion',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   for(final sign in [-1,1]){
    final r=uranianContacts(a,b,(t)=>sign*(day(t)-1),dial:dial,orb:0.5);
    expect(r.map((c)=>c.kind),[UranianContactKind.ingress,UranianContactKind.exact,UranianContactKind.egress]);
   }
  }
 });
 test('Orb boundary at scan endpoints is not inferred as a crossing',(){
  final r=uranianContacts(a,b,(t)=>(day(t)-1)*0.5,dial:90,orb:0.5);
  expect(r.map((c)=>c.kind),[UranianContactKind.boundary,UranianContactKind.exact,UranianContactKind.boundary]);
 });
 test('Station touching orb boundary is a single tangent',(){
  final r=uranianContacts(a,b,(t)=>0.5+(day(t)-1).abs(),dial:90,orb:0.5,stations:[a.add(const Duration(days:1))]);
  expect(r.length,1);
  expect(r.single.kind,UranianContactKind.tangent);
 });
 test('Zero orb yields only exact contact',(){
  final r=uranianContacts(a,b,(t)=>day(t)-1,dial:90);
  expect(r.single.kind,UranianContactKind.exact);
 });
}
