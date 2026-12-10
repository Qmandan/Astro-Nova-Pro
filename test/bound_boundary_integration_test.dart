import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/almuten.dart';
import '../lib/figuris.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';

const p=BoundProfile.solarFirePtolemaic;
const b=BoundSignBoundary.firstDegreePreviousSign;
void main(){
 test('Essential scores and Almuten change only term points',(){
  final modern=essentialScores(0.5,day:true,boundProfile:p);
  final expected=Map<String,int>.of(modern);
  expected['Jüpiter']=expected['Jüpiter']!-2;
  expected['Satürn']=expected['Satürn']!+2;
  expect(essentialScores(0.5,day:true,boundProfile:p,boundary:b),expected);
  expect(almutenScores([0.5],day:true,boundProfile:p,boundary:b),expected);
  expect(almutenScores([0.5],day:true,boundProfile:p),modern);
 });
 test('Reception and mutual reception propagate boundary',(){
  final mars=Planet('Mars',0.5,0.5);
  final saturn=Planet('Satürn',10,0.1);
  final planets=[mars,saturn,Planet('Jüpiter',100,0.1)];
  final rows=receptionCandidates(planets,day:true,boundProfile:p,boundary:b);
  expect(rows.any((r)=>r.guest=='Mars'&&r.host=='Satürn'&&r.dignities.contains(ReceptionDignity.bound)),isTrue);
  expect(qualifiedReceptions(planets,day:true,boundProfile:p,boundary:b,policy:ReceptionAspectPolicy.unrestricted).any((r)=>r.guest=='Mars'&&r.host=='Satürn'&&r.dignities.contains(ReceptionDignity.bound)),isTrue);
  expect(mutualReceptionEvidence(mars,planets,day:true,boundProfile:p,boundary:b).any((r)=>r.outgoing.host=='Satürn'&&r.outgoing.dignities.contains(ReceptionDignity.bound)),isTrue);
 });
 test('Combined dignity preserves accidental score',(){
  final saturn=Planet('Satürn',0.5,0.1);
  final c=ChartData([saturn,Planet('Güneş',100,1)],List.generate(12,(i)=>i*30.0),0,270);
  final modern=combinedDignity(saturn,c,day:true,boundProfile:p);
  final historical=combinedDignity(saturn,c,day:true,boundProfile:p,boundary:b);
  expect(essentialDignityItems(saturn,day:true,boundProfile:p,boundary:b).any((x)=>x.key=='bound'),isTrue);
  expect(historical.essentialNet,modern.essentialNet+7);
  expect(historical.accidental.net,modern.accidental.net);
 });
 test('Figuris propagates boundary to point scores',(){
  final c=ChartData([Planet('Güneş',0.5,1),Planet('Ay',100,13),Planet('Satürn',82,0.1),Planet('Jüpiter',100,0.1)],List.generate(12,(i)=>i*30.0),0.5,270);
  final t=DateTime.utc(2000);
  final hour=PlanetHour('Güneş',1,true,t,t.add(const Duration(hours:1)));
  final sy=Syzygy(t,0.5,true);
  final modern=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:p);
  final historical=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:p,boundary:b);
  for(final i in [0,2,4]){
   expect(historical['Satürn']![i],modern['Satürn']![i]+2);
   expect(historical['Jüpiter']![i],modern['Jüpiter']![i]-2);
  }
 });
}
