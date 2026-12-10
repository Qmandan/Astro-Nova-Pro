import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/relationship.dart';
import '../lib/pro_analysis.dart';
import '../lib/analysis.dart';

ChartData chart(double x,{EngineSettings settings=const EngineSettings(),String name='Güneş',int houses=12})=>ChartData([Planet(name,x,1),Planet('Ay',norm(x+90),12)],List.generate(houses,(i)=>norm(x+i*30)),x,norm(x+270),settings:settings);
void main(){
 test('AUDIT-07 composite circular geometry and symmetry',(){
  for(var a=0;a<360;a+=5){
   for(final d in [-179.0,-90.0,-2.0,0.0,2.0,90.0,179.0]){
    final b=norm(a+d);
    final c=composite(chart(a.toDouble()),chart(b));
    final reverse=composite(chart(b),chart(a.toDouble()));
    expect(separation(c.asc,norm(a+d/2)),lessThan(1e-8));
    expect(separation(c.asc,reverse.asc),lessThan(1e-8));
    for(var i=0;i<12;i++){
     expect(separation(c.houses[i],norm(a+d/2+i*30)),lessThan(1e-8));
    }
    expect(separation(c.planets[0].longitude,c.planets[1].longitude),closeTo(90,1e-8));
   }
  }
  expect(midpoint(359,1),0);
  expect(()=>midpoint(0,180),throwsStateError);
 });
 test('AUDIT-07 incompatible composite inputs rejected',(){
  final a=chart(10);
  expect(()=>composite(a,chart(20,settings:const EngineSettings(ayanamsa:Ayanamsa.lahiri))),throwsArgumentError);
  expect(()=>composite(a,chart(20,settings:const EngineSettings(meanHouses:true))),throwsArgumentError);
  expect(()=>composite(a,chart(20,name:'Mars')),throwsArgumentError);
  expect(()=>composite(a,chart(20,houses:11)),throwsArgumentError);
  expect(()=>composite(a,chart(20,settings:const EngineSettings(nodeMode:LunarNodeMode.meanNode))),throwsArgumentError);
 });
 test('AUDIT-07 Davison UTC and geographic midpoint',(){
  final a=DateTime.utc(2000,2,28,12),b=DateTime.utc(2000,3,1,12);
  expect(davisonTime(a,b),DateTime.utc(2000,2,29,12));
  expect(davisonTime(b,a),davisonTime(a,b));
  final g=geographicMidpoint(0,179,0,-179);
  expect(g[0],closeTo(0,1e-8));
  expect(g[1].abs(),closeTo(180,1e-8));
  final h=geographicMidpoint(20,30,40,30);
  expect(h[0],closeTo(30,1e-8));
  expect(h[1],closeTo(30,1e-8));
  expect(()=>geographicMidpoint(0,0,0,180),throwsStateError);
 });
 test('AUDIT-07 synastry all supported aspect angles',(){
  for(final angle in [0,30,45,60,90,120,135,150,180]){
   for(final sign in [-1,1]){
    final a=Planet('Güneş',359,1),b=Planet('Ay',norm((359+sign*angle).toDouble()),12);
    final result=crossAspects([a],[b],{angle:0.001});
    expect(result.length,1);
    expect(result.single.angle,angle);
    expect(result.single.orb,lessThan(1e-8));
   }
  }
 });
}
