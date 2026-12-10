import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog.dart';
import 'package:astro_nova_pro/catalog_engine.dart';
import 'package:astro_nova_pro/analysis.dart';
void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Catalog native reference coordinates and strict backend rejection',(){
 final rows=jsonDecode(File('validation/catalog_reference.json').readAsStringSync())['cases'] as List;
 for(final r in rows){
 final utc=DateTime.fromMillisecondsSinceEpoch(((r['jd']-2440587.5)*86400000).round(),isUtc:true);
 final e=r['number']==null?CatalogEntry(r['star'],r['star']):asteroid(r['number']);
 final report=calculateCatalog(utc,path!,[e]);
 if(r['accepted']==false){expect(report.positions,isEmpty,reason:e.key);expect(report.errors,contains(e.key));continue;}
 expect(report.errors,isEmpty,reason:e.key);final p=report.positions.single;
 expect(separation(p.longitude,(r['longitude'] as num).toDouble()),lessThan(0.0001));
 expect(separation(p.ra,(r['ra'] as num).toDouble()),lessThan(0.0001));
 expect(p.latitude,closeTo(r['latitude'],0.0001));expect(p.declination,closeTo(r['declination'],0.0001));expect(p.speed,closeTo(r['speed'],0.0001));
 }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
