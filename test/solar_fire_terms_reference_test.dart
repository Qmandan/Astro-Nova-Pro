import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';

// Solar Fire 9 User Guide (2014), section 10.12.3.2, pp.454–455.
// Independent transcription as planet letters and interval widths.
// J Jupiter, V Venus, M Mercury, A Mars, S Saturn.
const referencePtolemaic=[
'J6 V8 M7 A5 S4','V8 M7 J7 S4 A4','M7 J7 V7 S4 A5',
'A6 J7 M7 V7 S3','S6 M7 V6 J6 A5','M7 V6 J5 S6 A6',
'S6 V5 J8 M5 A6','A6 J8 V7 M6 S3','J8 V6 M5 S6 A5',
'V6 M6 J7 A6 S5','S6 M6 V8 J5 A5','V8 J6 M6 A6 S4'];
const referenceEgyptian=[
'J6 V6 M8 A5 S5','V8 M6 J8 S5 A3','M6 J6 V5 A7 S6',
'A7 V6 M6 J7 S4','J6 V5 S7 M6 A6','M7 V10 J4 A7 S2',
'S6 M8 J7 V7 A2','A7 V4 M8 J5 S6','J12 V5 M4 S5 A4',
'M7 J7 V8 S4 A4','M7 V6 J7 A5 S5','V12 J4 M3 A9 S2'];
const names={'J':'Jüpiter','V':'Venüs','M':'Merkür','A':'Mars','S':'Satürn'};
void verify(List<String> reference,BoundProfile profile){
 for(var sign=0;sign<12;sign++){
  var degree=0;
  for(final term in reference[sign].split(' ')){
   final width=int.parse(term.substring(1));
   for(var d=0;d<width;d++){
    for(final fraction in [0.0,0.5,0.99999]){
     final longitude=sign*30+degree+d+fraction;
     expect(boundRuler(longitude,boundProfile:profile),names[term[0]],reason:'$profile longitude $longitude');
    }
   }
   degree+=width;
  }
  expect(degree,30);
 }
}
void main(){
 test('Solar Fire Ptolemaic profile matches manual',()=>verify(referencePtolemaic,BoundProfile.solarFirePtolemaic));
 test('Historical Lilly profile retains current baseline',()=>verify(referencePtolemaic,BoundProfile.lilly1647));
 test('Solar Fire Egyptian table matches Egyptian profile',()=>verify(referenceEgyptian,BoundProfile.egyptian));
}
