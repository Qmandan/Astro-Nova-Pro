import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental.dart';
import '../lib/ephemeris.dart';
void main(){test('solar boundaries',(){expect(solarCondition(17/60),'cazimi');expect(solarCondition(0.3),'combust');expect(solarCondition(8.5),'beams');expect(solarCondition(17),'free');});test('retrograde and wrap',(){final p=Planet('Mars',359,-0.2);final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(i)=>i*30.0),0,270);final a=accidental(p,c);expect(a.any((x)=>x.key=='retro'),true);expect(a.any((x)=>x.key=='beams'),true);});test('Lilly house scores across all twelve houses',(){
 final expected=[5,3,1,4,3,-2,4,-2,2,5,4,-5];
 for(var i=0;i<12;i++){
 final p=Planet('Mars',i*30.0+10,0.6);
 final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(j)=>j*30.0),0,270);
 expect(accidental(p,c).first.score,expected[i],reason:'house ${i+1}');
 }
});test('Same sign combustion',(){
 final p=Planet('Mars',5,0.6);
 final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(i)=>i*30.0),0,270);
 expect(accidental(p,c).any((x)=>x.key=='combust'),isTrue);
});
test('Partile benefic and malefic contacts',(){
 final p=Planet('Merkür',10.2,1);
 final rows=accidentalContacts(p,[p,Planet('Venüs',70.9,1),Planet('Jüpiter',130.1,0.1),Planet('Satürn',100.5,0.03),Planet('Mars',190.9,0.5)]);
 expect(rows.map((r)=>r.score),[3,4,-3,-4]);
 expect(accidentalContacts(p,[Planet('Venüs',71.0,1)]),isEmpty);
});
test('True node and opposite south node',(){
 final node=Planet('Kuzey Ay Düğümü',359.8,-0.05);
 expect(accidentalContacts(Planet('Ay',359.1,13),[node]).single.score,4);
 expect(accidentalContacts(Planet('Ay',179.1,13),[node]).single.score,-4);
});
test('Same sign bodily besiegement',(){
 final p=Planet('Ay',15,13);
 final rows=accidentalContacts(p,[Planet('Mars',10,0.5),Planet('Satürn',20,0.03)]);
 expect(rows.single.key,'besieged');
 expect(rows.single.score,-5);
});

test('Optional cusp rule across all houses including Aries wrap',(){
 final cusps=List.generate(12,(i)=>i*30.0);
 for(var i=0;i<12;i++){
 final c=cusps[i];
 expect(accidentalHouse(c-5,cusps,cuspOrb:5),i+1);
 expect(accidentalHouse(c-5.001,cusps,cuspOrb:5),(i+11)%12+1);
 expect(accidentalHouse(c-1,cusps),(i+11)%12+1);
 expect(accidentalHouse(c,cusps,cuspOrb:5),i+1);
 }
});
test('Fixed star orb and zodiac wrap',(){
 final p=Planet('Ay',359.5,13);
 expect(accidentalStars(p,{'regulus':0.5}).single.score,6);
 expect(accidentalStars(p,{'spica':0.501}),isEmpty);
 expect(accidentalStars(p,{'algol':359.5}).single.score,-5);
 expect(accidentalStars(p,{}),isEmpty);
});

test('Lilly chapter XXVIII daily motion example',(){
 final names=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn'];
 final speeds=[57/60,11+54/60,1+44/60,1+13/60,35/60,13/60,2/60];
 final planets=[for(var i=0;i<7;i++)Planet(names[i],i*40.0,speeds[i])];
 final chart=ChartData(planets,List.generate(12,(i)=>i*30.0),0,270);
 final expected=['slow','slow','fast','fast','fast','fast','slow'];
 for(var i=0;i<7;i++){
 expect(accidental(planets[i],chart).where((r)=>r.key=='fast'||r.key=='slow').single.key,expected[i],reason:names[i]);
 }
});

test('Solar phase dignity by planet and zodiac wrap',(){
 final sun=Planet('Güneş',5,1);
 for(final name in ['Merkür','Venüs','Mars','Jüpiter','Satürn','Ay']){
 final inner=['Merkür','Venüs','Ay'].contains(name);
 expect(solarPhaseDignity(Planet(name,355,1),sun).single.score,inner?-2:2);
 expect(solarPhaseDignity(Planet(name,15,1),sun).single.score,inner?2:-2);
 expect(solarPhaseDignity(Planet(name,5,1),sun),isEmpty);
 expect(solarPhaseDignity(Planet(name,185,1),sun),isEmpty);
 }
 expect(solarPhaseDignity(sun,sun),isEmpty);
});

test('Lilly star-specific orb boundaries',(){
 final p=Planet('Ay',358,13);
 for(final e in lillyStarOrbs.entries){
 expect(accidentalStars(p,{e.key: (358+e.value)%360},orbs:lillyStarOrbs).single.key,e.key);
 expect(accidentalStars(p,{e.key: (358+e.value+0.001)%360},orbs:lillyStarOrbs),isEmpty);
 expect(accidentalStars(p,{e.key: (358+e.value)%360},orbs:narrowStarOrbs),isEmpty);
 }
});

test('Integrated accidental totals and missing star metadata',(){
 final p=Planet('Merkür',10.2,1.1);
 final chart=ChartData([Planet('Güneş',340,1),p,Planet('Venüs',70.9,1),Planet('Satürn',100.5,0.03)],List.generate(12,(i)=>i*30.0),0,270);
 final partial=summarizeAccidental(p,chart);
 expect(partial.positive,21);
 expect(partial.negative,-3);
 expect(partial.net,18);
 expect(partial.starsComplete,isFalse);
 final full=summarizeAccidental(p,chart,stars:{'regulus':10.2,'spica':200,'algol':100});
 expect(full.positive,27);
 expect(full.negative,-3);
 expect(full.net,24);
 expect(full.starsComplete,isTrue);
});

test('Accidental ranking preserves ties and rejects incomplete totals',(){
 AccidentalSummary score(int n,{bool complete=true})=>AccidentalSummary([AccidentalItem('test','test',n)],starsComplete:complete);
 final scores={'Mars':score(-4),'Ay':score(10),'Venüs':score(10),'Merkür':score(2)};
 final ranked=rankAccidental(scores);
 expect(ranked.map((r)=>r.rank),[1,1,3,4]);
 expect(ranked.map((r)=>r.summary.net),[10,10,2,-4]);
 scores['Mars']=score(-4,complete:false);
 expect(()=>rankAccidental(scores),throwsStateError);
 expect(rankAccidental(scores,allowIncomplete:true).length,4);
 expect(rankAccidental({}),isEmpty);
});
}
