import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
void main(){
 test('South node is antipodal with unchanged longitudinal speed',(){
  for(final mode in LunarNodeMode.values){
   for(var d=0;d<360;d++){
    final c=ChartData([Planet('Kuzey Ay Düğümü',d.toDouble(),-0.05,latitude:0.0)],[],0,0,settings:EngineSettings(nodeMode:mode));
    expect(c.southNode.longitude,(d+180)%360);
    expect(c.southNode.speed,-0.05);
    expect(c.planets.length,1);
   }
  }
 });
 test('Reject non-node input',(){
  expect(()=>southLunarNode(Planet('Ay',0,1)),throwsArgumentError);
 });
}
