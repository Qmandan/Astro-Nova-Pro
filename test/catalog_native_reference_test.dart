import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog.dart';
import 'package:astro_nova_pro/catalog_engine.dart';
import 'package:astro_nova_pro/analysis.dart';
void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Catalog native reference coordinates and strict backend rejection',(){
 final fixture=jsonDecode(File(Platform.environment['ASTRO_CATALOG_REFERENCE'] ?? 'validation/catalog_reference.json').readAsStringSync()) as Map<String,dynamic>;
 final rows=fixture['cases'] as List;
 // Reproduce the reference's exact file set, not the larger offline bundle.
 final dir=Directory.systemTemp.createTempSync('astro_catalog_reference_');
 try {
 for(final entry in (fixture['files'] as Map<String,dynamic>).entries){
 final source=File('$path/${entry.key}');
 expect(sha256.convert(source.readAsBytesSync()).toString(),entry.value,reason:entry.key);
 final target=File('${dir.path}/${entry.key}');
 target.parent.createSync(recursive:true);source.copySync(target.path);
 }
 for(final r in rows){
 final utc=DateTime.fromMillisecondsSinceEpoch(((r['jd']-2440587.5)*86400000).round(),isUtc:true);
 final e=r['number']==null?CatalogEntry(r['star'],r['star']):asteroid(r['number']);
 final report=calculateCatalog(utc,dir.path,[e]);
 if(r['accepted']==false){expect(report.positions,isEmpty,reason:e.key);expect(report.errors,contains(e.key));continue;}
 expect(report.errors,isEmpty,reason:e.key);final p=report.positions.single;
 expect(separation(p.longitude,(r['longitude'] as num).toDouble()),lessThan(0.0001));
 expect(separation(p.ra,(r['ra'] as num).toDouble()),lessThan(0.0001));
 expect(p.latitude,closeTo(r['latitude'],0.0001));expect(p.declination,closeTo(r['declination'],0.0001));expect(p.speed,closeTo(r['speed'],0.0001));
 }
 // Missing asteroid data must still be rejected, even with a full reference bundle.
 final empty=Directory.systemTemp.createTempSync('astro_catalog_missing_');
 try {
 final missing=calculateCatalog(DateTime.utc(2000,1,1,12),empty.path,[asteroid(1)]);
 expect(missing.positions,isEmpty);expect(missing.errors,contains('asteroid:1'));
 } finally {empty.deleteSync(recursive:true);}
 } finally {dir.deleteSync(recursive:true);}
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
