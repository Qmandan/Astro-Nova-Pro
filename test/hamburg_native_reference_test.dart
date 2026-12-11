import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/hamburg.dart';
import '../lib/analysis.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-10 Hamburg native reference matrix',(){
  final path=env['ASTRO_EPHE_PATH']!;
  final fixture=jsonDecode(File(env['ASTRO_CATALOG_REFERENCE']!).readAsStringSync()) as Map<String,dynamic>;
  final rows=(fixture['hamburg'] as List).cast<Map<String,dynamic>>();
  expect(rows.length,40);
  final dates=rows.map((r)=>r['jd']).toSet();
  expect(dates.length,5);
  final dir=Directory.systemTemp.createTempSync('astro_hamburg_reference_');
  try{
   final files=fixture['files'] as Map<String,dynamic>;
   expect(files,contains('seorbel.txt'));
   for(final entry in files.entries){
    final source=File('$path/${entry.key}');
    expect(sha256.convert(source.readAsBytesSync()).toString(),entry.value,reason:entry.key);
    final target=File('${dir.path}/${entry.key}');
    target.parent.createSync(recursive:true);
    source.copySync(target.path);
   }
   var count=0;
   for(final jd in dates){
    final utc=DateTime.fromMillisecondsSinceEpoch((((jd as num)-2440587.5)*86400000).round(),isUtc:true);
    final result=hamburgPoints(utc,dir.path);
    expect(result.errors,isEmpty);
    expect(result.points.length,8);
    final group=rows.where((r)=>r['jd']==jd).toList();
    expect(group.map((r)=>r['number']).toSet(),{40,41,42,43,44,45,46,47});
    for(final row in group){
     final name=hamburgNames[(row['number'] as int)-40];
     final point=result.points.singleWhere((p)=>p.name==name);
     expect(separation(point.longitude,(row['longitude'] as num).toDouble()),lessThan(0.0001),reason:'$jd $name longitude');
     expect(point.speed,closeTo(row['speed'],0.0001),reason:'$jd $name speed');
     count++;
    }
   }
   expect(count,40);
   File('${dir.path}/seorbel.txt').deleteSync();
   expect(()=>hamburgPoints(DateTime.utc(2000),dir.path),throwsStateError);
   print('AUDIT-10 Hamburg reference comparisons=$count');
  }finally{dir.deleteSync(recursive:true);}
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
