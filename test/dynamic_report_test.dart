import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/dynamic_report.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('linear transit crosses natal conjunction',(){final start=DateTime.utc(2026,1,1);final houses=List.generate(12,(i)=>i*30.0);final natal=ChartData([Planet('Natal',10,0)],houses,0,90);final report=DynamicReport((t)=>ChartData([Planet('Transit',9+t.difference(start).inSeconds/3600,24)],houses,0,90));final events=report.scan(start,start.add(const Duration(hours:2)),natal,{0:0},{'Transit'});final exact=events.singleWhere((e)=>e.label.contains('kesin açı'));expect(exact.utc.difference(start).inSeconds,closeTo(3600,1));});}
