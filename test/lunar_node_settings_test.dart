import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 test('Swiss Ephemeris lunar node identifiers',(){
  expect(lunarNodeId(LunarNodeMode.trueNode),11);
  expect(lunarNodeId(LunarNodeMode.meanNode),10);
 });
 test('Default remains true node and explicit mean node is retained',(){
  expect(const EngineSettings().nodeMode,LunarNodeMode.trueNode);
  const settings=EngineSettings(mode:EphemerisMode.swiss,nodeMode:LunarNodeMode.meanNode);
  expect(settings.nodeMode,LunarNodeMode.meanNode);
  expect(settings.mode,EphemerisMode.swiss);
 });
}
