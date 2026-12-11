import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_continuous_longitude.dart';
void main(){
 final a=DateTime.utc(2024),b=a.add(const Duration(days:10));
 double d(DateTime t)=>t.difference(a).inMicroseconds/86400000000;
 test('Multiple wraps in either direction and unordered queries',(){
  for(final speed in [-800.0,-40.0,40.0,800.0]){
   final lift=ContinuousLongitude(a,b,(t)=>(359+speed*d(t))%360,speedBound: speed.abs()+1);
   for(final h in [240,0,127,1,239,60,12,180]){
    final t=a.add(Duration(hours:h));
    expect(lift.at(t),closeTo(359+speed*d(t),1e-8));
   }
  }
 });
 test('Reversal across zero',(){
  final lift=ContinuousLongitude(a,b,(t)=>(365-(d(t)-5)*(d(t)-5))%360,speedBound:11);
  for(var h=0;h<=240;h++){
   final t=a.add(Duration(hours:h));
   expect(lift.at(t),closeTo(365-(d(t)-5)*(d(t)-5),1e-8));
  }
 });
 test('Reject observed bound violations and invalid queries',(){
  expect(()=>ContinuousLongitude(a,b,(t)=>40*d(t),speedBound:1),throwsStateError);
  final lift=ContinuousLongitude(a,b,(_)=>0,speedBound:1);
  expect(()=>lift.at(a.subtract(const Duration(seconds:1))),throwsArgumentError);
 });
}
