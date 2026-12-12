import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog.dart';
import 'package:astro_nova_pro/catalog_engine.dart';

void main() {
  test('AUDIT-11 full catalog native coordinate matrix', () {
    final path = Platform.environment['ASTRO_EPHE_PATH']!;
    final reference = File('validation/catalog_coverage.json');
    expect(reference.existsSync(), isTrue);
    final data = jsonDecode(reference.readAsStringSync()) as Map<String,dynamic>;
    final rows = (data['cases'] as List).cast<Map<String,dynamic>>();
    expect(rows.length, asteroidNames.length * 3);
    final epochs = rows.map((r) => r['jd'] as num).toSet();
    expect(epochs.length, 3);
    double angular(double a, num b) => ((a-b+180)%360-180).abs();
    for (final jd in epochs) {
      final utc = DateTime.fromMillisecondsSinceEpoch(
        ((jd-2440587.5)*86400000).round(), isUtc:true);
      final report = calculateCatalog(utc,path,asteroidNames.keys.map(asteroid).toList());
      expect(report.errors,isEmpty,reason:'JD $jd');
      expect(report.positions.length,asteroidNames.length);
      final byNumber = {for(final p in report.positions) p.entry.number:p};
      final epochRows = rows.where((r)=>r['jd']==jd).toList();
      expect(epochRows.map((r)=>r['number']).toSet(),asteroidNames.keys.toSet());
      for(final r in epochRows) {
        final p=byNumber[r['number']]!;
        final label='${p.entry.name} JD $jd';
        expect(r['accepted'],isTrue,reason:label);
        expect(p.backend,'Swiss',reason:label);
        expect(angular(p.longitude,r['longitude'] as num),lessThan(0.0001),reason:'$label longitude');
        expect(p.latitude,closeTo(r['latitude'] as num,0.0001),reason:'$label latitude');
        expect(p.speed,closeTo(r['speed'] as num,0.0001),reason:'$label speed');
        expect(angular(p.ra,r['ra'] as num),lessThan(0.0001),reason:'$label RA');
        expect(p.declination,closeTo(r['declination'] as num,0.0001),reason:'$label declination');
      }
    }
  },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
