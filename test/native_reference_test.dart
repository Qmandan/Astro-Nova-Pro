import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/analysis.dart';
void main(){test('native Moshier reference',(){
 final rows=(jsonDecode(File('validation/moshier_reference.json').readAsStringSync())['cases'] as List);
 for(final r in rows){final utc=DateTime.fromMillisecondsSinceEpoch(((r['jd']-2440587.5)*86400000).round(),isUtc:true);
 final chart=Ephemeris().calculate(utc,38.4,27.1,'P');
 final p=chart.planets[r['body']==11?10:r['body'] as int];
 expect(separation(p.longitude,(r['longitude'] as num).toDouble()),lessThan(0.0001));
 expect(p.speed,closeTo(r['speed'],0.0001));}
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');}
