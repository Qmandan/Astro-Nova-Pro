import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/midpoints.dart';
void main(){test('wrap and opposite',(){final m=midpoints([Planet('A',350,0),Planet('B',10,0)]).single;expect(m.longitude,0);expect(m.opposite,180);});test('90 dial and exclusion',(){final a=Planet('A',350,0),b=Planet('B',10,0),c=Planet('C',90.5,0);final hits=midpointHits([a,b,c],midpoints([a,b]));expect(hits.single.point,c);expect(hits.single.orb,closeTo(.5,1e-9));});test('45 dial wrap',(){expect(dialDistance(44.9,.1,45),closeTo(.2,1e-9));});}
