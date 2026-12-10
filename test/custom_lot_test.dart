import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';
void main(){
 final chart=ChartData([],List.generate(12,(i)=>(350.0+i*30)%360),350,260,vertex:20,solarAltitude:10);
 test('custom lot uses angles houses and vertex',(){
  final p=lotComponents(chart);
  expect(p['DSC'],170);
  expect(p['IC'],80);
  expect(p['Ev 2'],20);
  expect(p['Anti-Vertex'],200);
  expect(const LotFormula('ASC','Ev 2','Vertex').calculate(chart),350);
  expect(const LotFormula('ASC','DSC','IC').calculate(chart),80);
  expect(const LotFormula('ASC','DSC','IC').calculate(chart,day:false),260);
 });
 test('missing component or day status fails explicitly',(){
  expect(()=>const LotFormula('ASC','Ay','MC').calculate(chart),throwsArgumentError);
  final unknown=ChartData([],[],350,260);
  expect(()=>const LotFormula('ASC','MC','IC').calculate(unknown),throwsStateError);
  expect(const LotFormula('ASC','MC','IC',reverseAtNight:false).calculate(unknown),170);
 });
}
