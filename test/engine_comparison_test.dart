import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('audit never accepts fallback flags',(){
 final data=jsonDecode(File('validation/engine_comparison.json').readAsStringSync());
 for(final r in data['rows']){
  if(r['status']=='error')continue;
  final mode=EphemerisMode.values.byName(r['requested'] as String);
  expect(engineMatches(r['flags'] as int,mode),r['status']=='accepted');
 }
});}
