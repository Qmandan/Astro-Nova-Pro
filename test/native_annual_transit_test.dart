import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/dynamic_report.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-03F annual transit scan versus monthly partitions',(){
  final ep=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!,meanHouses:true);
  var samples=0;
  ChartData sample(DateTime t){
   samples++;
   return settings.calculate(ep,t,38.4,27.1,'P');
  }
  final natal=sample(DateTime.utc(2000,1,1,12));
  final selected=natal.planets.map((p)=>p.name).toSet();
  final orbs={for(final a in [0,30,45,60,90,120,135,150,180])a:1.0};
  final start=DateTime.utc(2025),end=DateTime.utc(2026);
  final report=DynamicReport(sample);
  final watch=Stopwatch()..start();
  final annual=report.scan(start,end,natal,orbs,selected);
  watch.stop();
  print('AUDIT-03F annual events=${annual.length} samples=$samples elapsedMs=${watch.elapsedMilliseconds}');
  expect(annual,isNotEmpty);
  final keys=<String>{};
  for(var i=0;i<annual.length;i++){
   final e=annual[i];
   expect(e.utc.isBefore(start),isFalse);
   expect(e.utc.isAfter(end),isFalse);
   if(i>0)expect(e.utc.isBefore(annual[i-1].utc),isFalse);
   expect(keys.add('${e.utc.millisecondsSinceEpoch}:${e.label}'),isTrue);
  }
  final monthly=<DynamicEvent>[];
  for(var m=1;m<=12;m++){
   monthly.addAll(report.scan(DateTime.utc(2025,m),DateTime.utc(2025,m+1),natal,orbs,selected));
  }
  Map<String,List<DateTime>> grouped(List<DynamicEvent> events){
   final result=<String,List<DateTime>>{};
   for(final e in events){result.putIfAbsent(e.label,()=>[]).add(e.utc);}
   return result;
  }
  final a=grouped(annual),b=grouped(monthly);
  expect(a.keys.toSet(),b.keys.toSet());
  for(final label in a.keys){
   expect(a[label]!.length,b[label]!.length,reason:label);
   for(var i=0;i<a[label]!.length;i++){
    expect(a[label]![i].difference(b[label]![i]).inMilliseconds.abs(),lessThanOrEqualTo(1000),reason:label);
   }
  }
  expect(()=>report.scan(start,start.add(const Duration(days:367)),natal,orbs,selected),throwsArgumentError);
  expect(()=>report.scan(start,start,natal,orbs,selected),throwsArgumentError);
 },skip:env['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:15)));
}
