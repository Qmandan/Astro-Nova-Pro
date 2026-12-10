import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/relationship.dart';
ChartData chart(LunarNodeMode mode)=>ChartData([Planet('Kuzey Ay Düğümü',42,-0.05)],List.generate(12,(i)=>i*30.0),0,90,settings:EngineSettings(nodeMode:mode));
void main(){
 test('Composite rejects mixed node modes',(){
  expect(()=>composite(chart(LunarNodeMode.trueNode),chart(LunarNodeMode.meanNode)),throwsArgumentError);
 });
 test('Derived charts retain node mode',(){
  for(final mode in LunarNodeMode.values){
   final a=chart(mode);
   expect(composite(a,a).settings.nodeMode,mode);
   expect(draconic(a).settings.nodeMode,mode);
   expect(draconic(a).southNode.longitude,180);
  }
 });
}
