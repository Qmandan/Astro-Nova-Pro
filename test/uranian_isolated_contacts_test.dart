import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_isolated_contacts.dart';
void main(){
 final start=DateTime.utc(2024);
 final end=start.add(const Duration(days:2));
 double day(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Two contacts across a reversal on every dial',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   for(final center in [0.9,1.0,1.1]){
    final hits=isolatedContacts(start,end,(t)=>(day(t)-center)*(day(t)-center)-0.25,(t)=>2*(day(t)-center),(a,b)=>(2.0,2.0),dial:dial);
    expect(hits.length,2);
    for(var i=0;i<2;i++){
     final expected=start.add(Duration(microseconds:((center+(i==0?-0.5:0.5))*86400000000).round()));
     expect(hits[i].utc.difference(expected).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
    }
   }
  }
 });
 test('Exact tangent contact at exact station is emitted once',(){
  final hits=isolatedContacts(start,end,(t)=>(day(t)-1)*(day(t)-1),(t)=>2*(day(t)-1),(a,b)=>(2.0,2.0),dial:90);
  expect(hits.length,1);
  expect(hits.single.utc,start.add(const Duration(days:1)));
 });
 test('Possible tangent inside nonexact bracket fails closed',(){
  const center=0.912345;
  expect(()=>isolatedContacts(start,end,(t)=>(day(t)-center)*(day(t)-center),(t)=>2*(day(t)-center),(a,b)=>(2.0,2.0),dial:90),throwsStateError);
 });
}
