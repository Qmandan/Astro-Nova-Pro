import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){
 test('Natal veri motor ayarını korur',(){
  const settings=EngineSettings(mode:EphemerisMode.jpl,path:'/data',jplFile:'de431.eph');
  final chart=ChartData([],[],0,0,settings:settings);
  expect(chart.settings.mode,EphemerisMode.jpl);
  expect(chart.settings.path,'/data');
  expect(chart.settings.jplFile,'de431.eph');
 });
 test('Motor geri dönüşü kabul edilmez',(){
  expect(engineMatches(4|256,EphemerisMode.swiss),false);
  expect(engineMatches(2|256,EphemerisMode.swiss),true);
 });
}
