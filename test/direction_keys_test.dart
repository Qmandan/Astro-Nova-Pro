import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/primary_directions.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){
 test('static rates',(){expect(directionRate(DirectionKey.cardan),closeTo(59/60,1e-12));expect(directionRate(DirectionKey.naibod),closeTo(0.98564736,1e-12));expect(directionRate(DirectionKey.custom,customRate:1.2),1.2);expect(()=>directionRate(DirectionKey.custom,customRate:0),throwsArgumentError);});
 test('custom key changes meridian age',(){final c=ChartData([Planet('Sun',90,1)],[],0,0);final h=meridianDirections(c,23.44,DirectionKey.custom,customRate:1.2);expect(h.where((x)=>x.angle=='MC'&&!x.converse).single.years,closeTo(75,1e-9));});
 test('UTC date conversion',(){final b=DateTime.utc(2000,1,1);expect(directionDate(b,0),b);expect(directionDate(b,1).difference(b).inSeconds,31556926);});
}
