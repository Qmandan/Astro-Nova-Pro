import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_contacts.dart';

void main(){
 final start=DateTime.utc(2025,1,1);
 final end=start.add(const Duration(days:10));
 double days(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Analytic linear roots in both directions across six dials and orb boundaries',(){
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   for(final speed in [-100.0,-20.0,20.0,100.0]){
    for(final orb in [0.0,0.5,1.0,2.0]){
     final expected=<double>[];
     for(var k=-100;k<=100;k++){
      for(final offset in <double>{0,-orb,orb}){
       final t=(k*dial+offset-7)/speed;
       if(t>=0&&t<=10)expected.add(t);
      }
     }
     expected.sort();
     final hits=uranianContacts(start,end,(t)=>7+speed*days(t),dial:dial,orb:orb);
     expect(hits.length,expected.length);
     for(var i=0;i<hits.length;i++){
      expect((days(hits[i].utc)-expected[i]).abs()*86400,lessThanOrEqualTo(1.00001));
     }
    }
   }
  }
 });
 test('Retrograde reversal produces both contacts and one exact tangent',(){
  final station=start.add(const Duration(days:5));
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final hits=uranianContacts(start,end,(t)=>dial*(days(t)-5)*(days(t)-5)/4,dial:dial,stations:[station,station]);
   expect(hits.where((h)=>h.level==0).single.utc,station);
   final pair=hits.where((h)=>h.level==dial).toList();
   expect(pair.length,2);
   expect((days(pair.first.utc)-3).abs()*86400,lessThanOrEqualTo(1.00001));
   expect((days(pair.last.utc)-7).abs()*86400,lessThanOrEqualTo(1.00001));
  }
 });
 test('Reject invalid bounds and nonfinite or constant residual',(){
  expect(()=>uranianContacts(start,end,(_)=>double.nan,dial:90),throwsStateError);
  expect(()=>uranianContacts(start,end,(_)=>0,dial:90),throwsStateError);
  expect(()=>uranianContacts(start,end,days,dial:90,orb:45),throwsArgumentError);
  expect(()=>uranianContacts(start,end,days,dial:90,stations:[start]),throwsArgumentError);
 });
}
