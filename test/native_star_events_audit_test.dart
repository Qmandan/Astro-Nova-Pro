import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/catalog.dart';
import '../lib/star_events.dart';
import '../lib/star_motion.dart';

void main(){
 final env=Platform.environment;
 test('AUDIT-11 native stellar event and motion matrix',(){
  final path=env['ASTRO_EPHE_PATH']!;
  var count=0;
  for(final name in ['Sirius','Regulus','Spica']){
   final entry=CatalogEntry(name,name);
   for(final date in [DateTime.utc(1980,1,1),DateTime.utc(2000,1,1),DateTime.utc(2025,7,1)]){
    final motion=starMotion(entry,date,path);
    for(final ra in [motion.j2000Ra,motion.dateRa]){
     expect(ra.isFinite,isTrue);expect(ra,inInclusiveRange(0,360));
    }
    for(final dec in [motion.j2000Dec,motion.dateDec]){
     expect(dec.isFinite,isTrue);expect(dec,inInclusiveRange(-90,90));
    }
    for(final loc in [(38.4,27.1),(-33.86,151.2),(51.48,0.0)]){
     for(final refraction in [true,false]){
      final events=starEvents(entry,date,path,loc.$1,loc.$2,refraction:refraction);
      expect(events.length,4);
      expect(events.map((e)=>e.label).toSet().length,4);
      for(final e in events){
       expect(e.error,isNull,reason:'$name ${e.label}');
       expect(e.utc,isNotNull);
       expect(e.utc!.isBefore(date),isFalse);
       expect(e.utc!.difference(date).inHours,lessThan(25));
       final next=starEvents(entry,e.utc!.add(const Duration(seconds:2)),path,loc.$1,loc.$2,refraction:refraction).singleWhere((x)=>x.label==e.label);
       expect(next.error,isNull);
       expect(next.utc!.difference(e.utc!).inMinutes,inInclusiveRange(1430,1442));
      }
      count++;
     }
    }
   }
  }
  expect(count,54);
  print('AUDIT-11 stellar event cases=$count');
 },skip:env['ASTRO_NATIVE_TEST']!='1');
}
