import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental.dart';
import '../lib/almuten.dart';
import '../lib/classical.dart';
import '../lib/figuris.dart';
import '../lib/ephemeris.dart';

void main(){
 test('AUDIT-08C solar condition and cusp boundaries',(){
  const eps=0.000001;
  for(final row in [(17/60-eps,'cazimi'),(17/60,'cazimi'),(17/60+eps,'combust'),(8.5-eps,'combust'),(8.5,'beams'),(17-eps,'beams'),(17.0,'free'),(180.0,'free')]){
   expect(solarCondition(row.$1),row.$2);
  }
  for(var rotation=0;rotation<360;rotation+=15){
   final cusps=List.generate(12,(i)=>(rotation+i*30.0)%360);
   for(var i=0;i<12;i++){
    final c=cusps[i];
    expect(accidentalHouse(c,cusps),i+1);
    expect(accidentalHouse(c-5+eps,cusps,cuspOrb:5),i+1);
    expect(accidentalHouse(c-5-eps,cusps,cuspOrb:5),(i+11)%12+1);
   }
  }
  final a=AccidentalSummary([const AccidentalItem('a','a',5),const AccidentalItem('b','b',-2)],starsComplete:true);
  final b=AccidentalSummary([const AccidentalItem('a','a',3)],starsComplete:true);
  final c=AccidentalSummary([],starsComplete:true);
  expect(a.positive,5);expect(a.negative,-2);expect(a.net,3);
  expect(rankAccidental({'A':a,'B':b,'C':c}).map((x)=>x.rank),[1,1,3]);
 });
 test('AUDIT-08F all weekdays and unequal planetary hours',(){
  const order=['Satürn','Jüpiter','Mars','Güneş','Venüs','Merkür','Ay'];
  const first=['Ay','Mars','Merkür','Jüpiter','Venüs','Satürn','Güneş'];
  var count=0;
  for(var weekday=1;weekday<=7;weekday++){
   for(final daylight in [6,8,10,12,14,16,18]){
    final rise=DateTime.utc(2025,1,6+weekday-1,6);
    final set=rise.add(Duration(hours:daylight));
    final next=rise.add(const Duration(hours:24));
    for(var i=0;i<24;i++){
     final base=i<12?rise:set;
     final length=(i<12?daylight:24-daylight)*5;
     final start=base.add(Duration(minutes:(i%12)*length));
     final end=start.add(Duration(minutes:length));
     for(final t in [start,start.add(Duration(seconds:length*30)),end.subtract(const Duration(microseconds:1))]){
      final h=planetaryHour(t,rise,set,next,weekday);
      expect(h.index,i+1);expect(h.day,i<12);
      expect(h.ruler,order[(order.indexOf(first[weekday-1])+i)%7]);
      expect(h.start,start);expect(h.end,end);
      expect(planetaryDayRuler(h),first[weekday-1]);
      count++;
     }
    }
   }
  }
  expect(count,3528);
 });
 test('AUDIT-08E Figuris isolated weight channels',(){
  final t=DateTime.utc(2025);
  for(var rotation=0;rotation<360;rotation+=30){
   final c=ChartData(List.generate(7,(i)=>Planet(classicalNames[i],(rotation+i*47.0)%360,1)),List.generate(12,(i)=>(rotation+i*30.0)%360),rotation.toDouble(),(rotation+270.0)%360);
   final sy=Syzygy(t,(rotation+83.0)%360,true);
   for(final day in [true,false]){
    final h=PlanetHour('Ay',day?1:13,day,t,t.add(const Duration(hours:1)));
    for(final profile in BoundProfile.values){
     final full=figurisScores(c,sy,h,'Güneş',defaultFigurisWeights,boundProfile:profile);
     final sum={for(final n in classicalNames)n:List.filled(9,0)};
     for(var k=0;k<22;k++){
      final weights=List.filled(22,0);weights[k]=defaultFigurisWeights[k];
      final part=figurisScores(c,sy,h,'Güneş',weights,boundProfile:profile);
      // Oriental thresholds select a branch before applying its weight.
      for(final n in classicalNames){
       for(var j=0;j<9;j++){sum[n]![j]+=part[n]![j];}
      }
     }
     expect(full,sum);
     expect(full['Güneş']![6],defaultFigurisWeights[5]);
     expect(full['Ay']![7],defaultFigurisWeights[6]);
    }
   }
  }
 });
}
