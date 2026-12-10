import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/analysis.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('wrap and houses',(){expect(separation(359,1),2);expect(houseOf(359,List.generate(12,(i)=>i*30.0)),12);expect(houseOf(0,List.generate(12,(i)=>i*30.0)),1);});test('applying opposition',(){final a=aspects([Planet('A',0,0),Planet('B',179,1)],{180:8});expect(a.single.phase,'Yaklaşan');});}
