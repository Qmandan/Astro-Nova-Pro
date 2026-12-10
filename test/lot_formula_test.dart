import 'package:flutter_test/flutter_test.dart';
import '../lib/extra_points.dart';
void main(){
 test('lot formula wraps and reverses correctly',(){
  expect(evaluateLot(350,30,10,day:true),10);
  expect(evaluateLot(10,30,50,day:true),350);
  expect(evaluateLot(350,30,10,day:false),330);
  expect(evaluateLot(350,30,10,day:false,reverseAtNight:false),10);
  expect(evaluateLot(710,-330,370,day:true),10);
 });
 test('lot formula rejects nonfinite components',(){
  for(final x in [double.nan,double.infinity,double.negativeInfinity]){
   expect(()=>evaluateLot(x,0,0,day:true),throwsArgumentError);
   expect(()=>evaluateLot(0,x,0,day:true),throwsArgumentError);
   expect(()=>evaluateLot(0,0,x,day:true),throwsArgumentError);
  }
 });
}
