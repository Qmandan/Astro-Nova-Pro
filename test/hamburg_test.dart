import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/hamburg.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('planet picture wraps zodiac',(){final p=PlanetPicture(Planet('A',350,0),Planet('B',30,0),Planet('C',10,0));expect(p.longitude,10);});test('three distinct points produce three pictures',(){expect(planetPictures([Planet('A',0,0),Planet('B',1,0),Planet('C',2,0)]).length,3);});}
