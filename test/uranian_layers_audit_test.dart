import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_layers.dart';
import '../lib/uranian_formula.dart';

ChartData chart(double sun,double moon,{EngineSettings settings=const EngineSettings()})=>ChartData([Planet('Sun',sun,1),Planet('Moon',moon,13)],List.generate(12,(i)=>i*30.0),40,130,settings:settings);

void main(){
 test('All five layers retain original coordinates and distinct identities',(){
  final random=Random(20261211);
  for(var i=0;i<500;i++){
   final charts={for(final l in UranianLayer.values)l:chart(random.nextInt(21600)/60,random.nextInt(21600)/60)};
   final factors=uranianChartLayers(charts);
   final positions=uranianFactorPositions(factors);
   expect(positions.length,25);
   for(final l in charts.keys){
    for(final p in charts[l]!.planets){
     expect(positions[UranianFactorId(l,UranianFactorKind.planet,p.name).key],p.longitude);
    }
   }
   final a=UranianFactorId(UranianLayer.transit,UranianFactorKind.planet,'Sun').key;
   final b=UranianFactorId(UranianLayer.natal,UranianFactorKind.planet,'Moon').key;
   final c=UranianFactorId(UranianLayer.solarArc,UranianFactorKind.planet,'Sun').key;
   final target=charts[UranianLayer.progressed]!.planets.first.longitude;
   final raw=(positions[a]!*60).round()+(positions[b]!*60).round()-(positions[c]!*60).round()-(target*60).round();
   for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
    final period=(dial*60).round();
    final remainder=raw%period;
    final expected=min(remainder,period-remainder)/60;
    final f=UranianFormula('Cross layer',[FormulaTerm(a,1),FormulaTerm(b,1),FormulaTerm(c,-1)],dial:dial);
    expect(f.distance(positions,target),closeTo(expected,1e-9));
   }
  }
 });
 test('Reject incompatible charts and missing or invalid coordinates',(){
  expect(()=>uranianChartLayers({}),throwsArgumentError);
  for(final settings in [const EngineSettings(ayanamsa:Ayanamsa.lahiri),const EngineSettings(nodeMode:LunarNodeMode.meanNode),const EngineSettings(meanHouses:true),const EngineSettings(mode:EphemerisMode.swiss)]){
   expect(()=>uranianChartLayers({UranianLayer.natal:chart(10,20),UranianLayer.transit:chart(30,40,settings:settings)}),throwsArgumentError);
  }
  expect(()=>uranianChartLayers({UranianLayer.natal:chart(double.nan,20)}),throwsArgumentError);
 });
}
