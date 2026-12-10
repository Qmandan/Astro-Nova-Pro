import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/primary_directions.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){
 test('equator horizon crossings',(){final p=equatorialPoint(0,0,23.44);expect(horizonSidereal(p,0,true),closeTo(270,1e-9));expect(horizonSidereal(p,0,false),closeTo(90,1e-9));});
 test('circumpolar',(){expect(horizonSidereal(const EquatorialPoint(0,80),60,true),isNull);});
 test('angular arc',(){final c=ChartData([Planet('Sun',0,1,latitude:0)],[],0,0);final r=angularDirections(c,23.44,0,DirectionKey.ptolemy,maxYears:100,aspects:[0]);expect(r.hits.where((h)=>h.angle=='DSC (0°)'&&!h.converse).single.arc,closeTo(90,1e-9));});
}
