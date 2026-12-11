import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_verified_contacts.dart';

void main(){
 final start=DateTime.utc(2024);
 final end=start.add(const Duration(days:2));
 double day(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Verified monotonic contacts across all six dials and both directions',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   for(final sign in [-1,1]){
    for(final orb in [0.0,0.5,1.0]){
     final hits=verifiedMonotonicContacts(start,end,(t)=>sign*dial*(day(t)-1),(t)=>sign*dial,dial:dial,orb:orb,accelerationBound:0.01,speedErrorBound:0.00001);
     final levels=<double>{-dial,0,dial};
     if(orb>0)levels.addAll([-dial+orb,-orb,orb,dial-orb]);
     expect(hits.length,levels.length);
     for(final level in levels){
      final hit=hits.singleWhere((h)=>h.level==level);
      final expected=start.add(Duration(microseconds:((1+level/(sign*dial))*86400000000).round()));
      expect(hit.utc.difference(expected).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
     }
    }
   }
  }
 });
 test('Unresolved turning points block complete contact claims',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   expect(()=>verifiedMonotonicContacts(start,end,(t)=>(day(t)-1)*(day(t)-1),(t)=>2*(day(t)-1),dial:dial,accelerationBound:2,speedErrorBound:0.00001),throwsStateError);
  }
 });
 test('Uncertain stationary motion and exhausted budget fail closed',(){
  expect(()=>verifiedMonotonicContacts(start,end,(t)=>0,(t)=>0,dial:90,accelerationBound:1,speedErrorBound:0.001,budget:10),throwsStateError);
 });
}
