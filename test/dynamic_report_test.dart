import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/dynamic_report.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('linear transit crosses natal conjunction',(){final start=DateTime.utc(2026,1,1);final houses=List.generate(12,(i)=>i*30.0);final natal=ChartData([Planet('Natal',10,0)],houses,0,90);final report=DynamicReport((t)=>ChartData([Planet('Transit',9+t.difference(start).inSeconds/3600,24)],houses,0,90));final events=report.scan(start,start.add(const Duration(hours:2)),natal,{0:0},{'Transit'});final exact=events.singleWhere((e)=>e.label.contains('kesin açı'));expect(exact.utc.difference(start).inSeconds,closeTo(3600,1));});
 test('exact aspect at start and internal boundary occurs once',(){
  final start=DateTime.utc(2026);
  final houses=List.generate(12,(i)=>i*30.0);
  for(final offset in [0,3]){
   final natal=ChartData([Planet('Natal',10,0)],houses,0,90);
   final report=DynamicReport((t)=>ChartData([Planet('Transit',10-offset+t.difference(start).inSeconds/3600,24)],houses,0,90));
   final events=report.scan(start,start.add(const Duration(hours:6)),natal,{0:0},{'Transit'});
   final exact=events.where((e)=>e.label.contains('kesin açı')).toList();
   expect(exact.length,1);
   expect(exact.single.utc.difference(start).inSeconds,closeTo(offset*3600,1));
  }
 });
 test('direct and retrograde orb entry and exit',(){
  final start=DateTime.utc(2026);
  final houses=List.generate(12,(i)=>i*30.0);
  final natal=ChartData([Planet('Natal',10,0)],houses,0,90);
  for(final direction in [1,-1]){
   final report=DynamicReport((t)=>ChartData([Planet('Transit',10+direction*(t.difference(start).inSeconds/3600-3),direction*24.0)],houses,0,90));
   final events=report.scan(start,start.add(const Duration(hours:6)),natal,{0:1},{'Transit'});
   for(final item in {'orb girişi':2,'kesin açı':3,'orb çıkışı':4}.entries){
    final event=events.singleWhere((e)=>e.label.contains(item.key));
    expect(event.utc.difference(start).inSeconds,closeTo(item.value*3600,1));
   }
  }
 });
}
