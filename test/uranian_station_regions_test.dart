import 'package:flutter_test/flutter_test.dart';
import '../lib/uranian_station_regions.dart';
void main(){
 final start=DateTime.utc(2024);
 DateTime t(int s)=>start.add(Duration(seconds:s));
 test('Merge touching and overlapping regions without hiding gaps',(){
  expect(stationRegions([(t(5),t(7)),(t(1),t(2)),(t(2),t(4)),(t(6),t(8)),(t(1),t(3))]),[(t(1),t(4)),(t(5),t(8))]);
  expect(stationRegions([]),isEmpty);
  expect(()=>stationRegions([(t(2),t(1))]),throwsArgumentError);
 });
}
