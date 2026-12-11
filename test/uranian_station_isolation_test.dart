import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_station_isolation.dart';
void main(){
 final start=DateTime.utc(2024);
 final end=start.add(const Duration(days:1));
 double day(DateTime t)=>t.difference(start).inMicroseconds/86400000000;
 test('Isolate close paired roots with analytic acceleration enclosures',(){
  for(final center in [0.2,0.5,0.8]){
   for(final width in [0.01,0.001,0.0001]){
    final scan=isolateStations(start,end,(t)=>(day(t)-center)*(day(t)-center)-width*width,(a,b)=>(2*(day(a)-center),2*(day(b)-center)));
    expect(scan.complete,isTrue);
    expect(scan.brackets.length,2);
    for(var i=0;i<2;i++){
     final expected=start.add(Duration(microseconds:((center+(i==0?-width:width))*86400000000).round()));
     final (a,b)=scan.brackets[i];
     expect(expected.isBefore(a),isFalse);
     expect(expected.isAfter(b),isFalse);
     expect(b.difference(a).inMicroseconds,lessThanOrEqualTo(1000000));
    }
   }
  }
 });
 test('Exact boundary root is not duplicated',(){
  final scan=isolateStations(start,end,(t)=>day(t)-0.5,(a,b)=>(1.0,1.0));
  expect(scan.complete,isTrue);
  expect(scan.brackets.length,1);
 });
 test('Tangent speed root stays unresolved without strict monotonicity',(){
  final scan=isolateStations(start,end,(t)=>(day(t)-0.5)*(day(t)-0.5),(a,b)=>(2*(day(a)-0.5),2*(day(b)-0.5)));
  expect(scan.complete,isFalse);
 });
 test('Invalid enclosure is rejected',(){
  expect(()=>isolateStations(start,end,day,(a,b)=>(0.0,0.0)),throwsStateError);
 });
}
