import 'package:flutter_test/flutter_test.dart';
import '../lib/almuten.dart';
import '../lib/classical.dart';
import '../lib/figuris.dart';
import '../lib/ephemeris.dart';

void main(){
 test('Almuten explicit Lilly bounds add two points to Saturn in Gemini',(){
  final legacy=almutenScores([82.0],day:true,boundProfile:BoundProfile.legacyPtolemy);
  final lilly=almutenScores([82.0],day:true,boundProfile:BoundProfile.lilly1647);
  expect(lilly['Satürn'],legacy['Satürn']!+2);
  expect(lilly['Mars'],legacy['Mars']!-2);
  expect(almutenScores([82.0],day:true),almutenScores([82.0],day:true,boundProfile:BoundProfile.egyptian));
 });
 test('Figuris uses selected bounds and triplicity for each point',(){
  final c=ChartData([Planet('Güneş',82,1),Planet('Ay',100,13),Planet('Satürn',82,0.1),Planet('Mars',100,0.5)],List.generate(12,(i)=>i*30.0),82,270);
  final t=DateTime.utc(2000);
  final hour=PlanetHour('Güneş',1,true,t,t.add(const Duration(hours:1)));
  final sy=Syzygy(t,82,true);
  final legacy=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:BoundProfile.legacyPtolemy);
  final lilly=figurisScores(c,sy,hour,'Güneş',defaultFigurisWeights,boundProfile:BoundProfile.lilly1647,profile:TriplicityProfile.lilly);
  for(final i in [0,2,4]){
   expect(lilly['Satürn']![i],legacy['Satürn']![i]+2);
  }
  expect(lilly['Mars']![1],legacy['Mars']![1]+3);
 });
}
