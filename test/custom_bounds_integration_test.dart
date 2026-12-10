import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/custom_bounds.dart';
import '../lib/almuten.dart';
import '../lib/figuris.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';

final custom=CustomBounds('Synthetic test',List.generate(12,(_)=>const [
 CustomBound('Satürn',6),CustomBound('Venüs',14),CustomBound('Merkür',21),
 CustomBound('Mars',26),CustomBound('Jüpiter',30)]));
const p=BoundProfile.solarFirePtolemaic;
void main(){
 test('Custom table overrides explicit profile without modifying it',(){
  expect(boundRuler(0.5,boundProfile:p,customBounds:custom),'Satürn');
  expect(boundRuler(0.5,boundProfile:p),'Jüpiter');
  expect(boundRuler(0.5,customBounds:custom,boundary:BoundSignBoundary.firstDegreePreviousSign),'Jüpiter');
  final expected=Map<String,int>.of(essentialScores(0.5,day:true,boundProfile:p));
  expected['Jüpiter']=expected['Jüpiter']!-2;
  expected['Satürn']=expected['Satürn']!+2;
  expect(essentialScores(0.5,day:true,boundProfile:p,customBounds:custom),expected);
  expect(almutenScores([0.5],day:true,boundProfile:p,customBounds:custom),expected);
 });
 test('Custom reception and mutual reception',(){
  final mars=Planet('Mars',0.5,0.5);
  final saturn=Planet('Satürn',10,0.1);
  final planets=[mars,saturn,Planet('Jüpiter',100,0.1)];
  bool match(Reception r)=>r.guest=='Mars'&&r.host=='Satürn'&&r.dignities.contains(ReceptionDignity.bound);
  expect(receptionCandidates(planets,day:true,boundProfile:p,customBounds:custom).any(match),isTrue);
  expect(qualifiedReceptions(planets,day:true,boundProfile:p,customBounds:custom,policy:ReceptionAspectPolicy.unrestricted).any(match),isTrue);
  expect(mutualReceptionEvidence(mars,planets,day:true,boundProfile:p,customBounds:custom).any((r)=>match(r.outgoing)),isTrue);
 });
 test('Custom combined dignity and Figuris',(){
  final saturn=Planet('Satürn',0.5,0.1);
  final c=ChartData([Planet('Güneş',0.5,1),Planet('Ay',100,13),saturn,Planet('Jüpiter',100,0.1)],List.generate(12,(i)=>i*30.0),0.5,270);
  final modern=combinedDignity(saturn,c,day:true,boundProfile:p);
  final changed=combinedDignity(saturn,c,day:true,boundProfile:p,customBounds:custom);
  expect(essentialDignityItems(saturn,day:true,customBounds:custom).any((x)=>x.key=='bound'),isTrue);
  expect(changed.essentialNet,modern.essentialNet+7);
  expect(changed.accidental.net,modern.accidental.net);
  final t=DateTime.utc(2000);
  final hour=PlanetHour('Güneş',1,true,t,t.add(const Duration(hours:1)));
  final sy=Syzygy(t,0.5,true);
  final a=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:p);
  final b=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:p,customBounds:custom);
  for(final i in [0,2,4]){
   expect(b['Satürn']![i],a['Satürn']![i]+2);
   expect(b['Jüpiter']![i],a['Jüpiter']![i]-2);
  }
 });
}
