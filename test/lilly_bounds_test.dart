import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';

void main(){
 test('Lilly intervals cover zodiac without gaps',(){
  for(var sign=0;sign<12;sign++){
   var start=0;
   final owners=<String>{};
   for(final item in lillyBounds[sign].split(' ')){
    final parts=item.split(':');
    final owner=classicalNames[int.parse(parts[0])];
    final end=int.parse(parts[1]);
    expect(end,greaterThan(start));
    owners.add(owner);
    for(var degree=start;degree<end;degree++){
     for(final fraction in [0.0,0.5,0.99999]){
      expect(boundRuler(sign*30+degree+fraction,boundProfile:BoundProfile.lilly1647),owner);
     }
    }
    start=end;
   }
   expect(start,30);
   expect(owners.length,5);
  }
 });
 test('Gemini Lilly Saturn and Mars sequence differs from legacy',(){
  expect(boundRuler(81,boundProfile:BoundProfile.lilly1647),'Satürn');
  expect(boundRuler(85,boundProfile:BoundProfile.lilly1647),'Mars');
  expect(boundRuler(81,boundProfile:BoundProfile.legacyPtolemy),'Mars');
  expect(boundRuler(360,boundProfile:BoundProfile.lilly1647),'Jüpiter');
 });
 test('Explicit profile reaches essential and reception engines',(){
  const profile=BoundProfile.lilly1647;
  final saturn=Planet('Satürn',82,0.1);
  final mercury=Planet('Merkür',82,1);
  expect(essentialDignityItems(saturn,day:true,boundProfile:profile).any((x)=>x.key=='bound'&&x.score==2),isTrue);
  expect(essentialScores(82,day:true,boundProfile:profile)['Satürn'],essentialScores(82,day:true,boundProfile:BoundProfile.legacyPtolemy)['Satürn']!+2);
  expect(receptionCandidates([saturn,mercury],day:true,boundProfile:profile).any((r)=>r.guest=='Merkür'&&r.host=='Satürn'&&r.dignities.contains(ReceptionDignity.bound)),isTrue);
 });
}
