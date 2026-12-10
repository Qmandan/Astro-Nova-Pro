import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/primary_directions.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('cardinal right ascension',(){expect(rightAscension(90,23.44),closeTo(90,1e-9));expect(rightAscension(270,23.44),closeTo(270,1e-9));});test('meridian arc and key',(){final c=ChartData([Planet('Sun',90,1)],[],0,0);final h=meridianDirections(c,23.44,DirectionKey.ptolemy);expect(h.where((x)=>x.angle=='MC'&&!x.converse).single.years,closeTo(90,1e-9));expect(h.where((x)=>x.angle=='IC'&&x.converse).single.years,closeTo(90,1e-9));});}
