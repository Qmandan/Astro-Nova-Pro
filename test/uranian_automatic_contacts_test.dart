import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_automatic_contacts.dart';
void main(){
 final a=DateTime.utc(2024),b=a.add(const Duration(days:2));
 double d(DateTime t)=>t.difference(a).inMicroseconds/86400000000;
 test('Automatic quadratic contacts retain uncertainty',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final r=automaticUranianContacts(a,b,(t)=>(d(t)-1)*(d(t)-1)-0.25,(t)=>2*(d(t)-1),dial:dial,accelerationBound:3);
   expect(r.contacts.length,2);
   expect(r.estimatedStations.length,1);
   expect(r.uncertaintyRegions,isNotEmpty);
   expect(r.certified,isFalse);
   for(var i=0;i<2;i++){
    expect(r.contacts[i].utc.difference(a.add(Duration(hours:12+24*i))).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
   }
  }
 });
 test('Unresolved same-sign region cannot silently pass',(){
  expect(()=>automaticUranianContacts(a,b,(t)=>d(t),(_)=>0.000001,dial:90,accelerationBound:3,budget:2),throwsStateError);
 });
}
