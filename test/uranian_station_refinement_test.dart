import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_station_refinement.dart';
void main(){
 final a=DateTime.utc(2024);
 final b=a.add(const Duration(minutes:1));
 test('Numerical station estimates in both directions',(){
  for(final root in [0.0,0.12,15.37,59.87,60.0]){
   for(final sign in [-1,1]){
    final t=estimateStation(a,b,(t)=>sign*(t.difference(a).inMicroseconds/1e6-root))!;
    expect((t.difference(a).inMicroseconds/1e6-root).abs(),lessThanOrEqualTo(0.1));
   }
  }
 });
 test('Same sign is not evidence of absence',(){
  expect(estimateStation(a,b,(t){final x=t.difference(a).inSeconds-30;return x*x-1.0;}),isNull);
  expect(()=>estimateStation(a,b,(_)=>double.nan),throwsStateError);
 });
}
