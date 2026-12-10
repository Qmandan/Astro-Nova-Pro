import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/relationship.dart';
void main(){
 const settings=EngineSettings(mode:EphemerisMode.swiss,path:'/ephe');
 final a=ChartData([Planet('Kuzey Ay Düğümü',20,0)],List.filled(12,30),40,50,settings:settings);
 test('Drakonik ayarları korur',()=>expect(draconic(a).settings, same(settings)));
 test('Kompozit ayarları korur',()=>expect(composite(a,a).settings,same(settings)));
 test('Farklı motorlar reddedilir',()=>expect(()=>composite(a,ChartData(a.planets,a.houses,a.asc,a.mc)),throwsArgumentError));
}
