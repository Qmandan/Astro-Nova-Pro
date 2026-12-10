import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 test('station split preserves two exact aspects and two orb crossings',(){
  final start=DateTime.utc(2025,1,1);
  ChartData sample(DateTime t){
   final h=t.difference(start).inMilliseconds/3600000.0-1.5;
   return ChartData([Planet('Test',100+0.04*h*h,1.92*h)],[],0,0);
  }
  final natal=ChartData([Planet('Ref',100.01,0)],[],0,0);
  final events=DynamicReport(sample).scan(start,start.add(const Duration(hours:3)),natal,{0:0.02},{'Test'});
  final exact=events.where((e)=>e.label.endsWith('kesin açı')).toList();
  expect(exact.length,2);
  expect(exact[0].utc.difference(start.add(const Duration(hours:1))).inMilliseconds.abs(),lessThanOrEqualTo(1000));
  expect(exact[1].utc.difference(start.add(const Duration(hours:2))).inMilliseconds.abs(),lessThanOrEqualTo(1000));
  expect(events.where((e)=>e.label.endsWith('orb girişi')).length,1);
  expect(events.where((e)=>e.label.endsWith('orb çıkışı')).length,1);
  expect(events.where((e)=>e.label.endsWith('Direkt hareket')).length,1);
 });
}
