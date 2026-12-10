import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/pro_analysis.dart';
void main(){test('Klasik asalet',(){expect(dignity(Planet('Güneş',5,1)),'Yücelim');expect(dignity(Planet('Mars',5,1)),'Yönetici');});test('Büyük üçgen',(){expect(patterns([Planet('A',0,1),Planet('B',120,1),Planet('C',240,1)],{120:1}).single,contains('Büyük üçgen'));});test('Transit fazı',(){expect(crossAspects([Planet('A',0,1)],[Planet('B',89,1)],{90:2}).single.phase,'Yaklaşan');});}
