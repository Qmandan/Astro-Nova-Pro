import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental_stars.dart';
import '../lib/analysis.dart';
void main(){
 final path=Platform.environment['ASTRO_EPHE_PATH'];
 test('Dignity stars resolve at J2000 and historical epoch',(){
 final modern=calculateDignityStars(DateTime.utc(2000,1,1,12),path!);
 final old=calculateDignityStars(DateTime.utc(1900,1,1,12),path!);
 expect(modern.keys,unorderedEquals(['regulus','spica','algol']));
 // Approximate J2000 tropical longitudes, sanity checks not precision references.
 expect(modern['regulus'],closeTo(149.83,0.2));
 expect(modern['spica'],closeTo(203.84,0.2));
 expect(modern['algol'],closeTo(56.17,0.2));
 for(final k in modern.keys){
 expect(separation(modern[k]!,old[k]!),inInclusiveRange(1.0,1.8),reason:k);
 }
 },skip:path==null||Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
