import 'analysis.dart';
import 'classical.dart';
import 'ephemeris.dart';
const accidentalWeights=<String,int>{'direct':4,'retro':-5,'fast':2,'slow':-2,'cazimi':5,'combust':-5,'beams':-4,'free':5,'oriental':2,'occidental':-2,'waxing':2,'waning':-2};
const meanSpeeds=[0.9856,13.1764,1.3833,1.2,0.524,0.0831,0.0335];
const accidentalHouses=[5,3,1,4,3,-2,4,-2,2,5,4,-5];
class AccidentalItem {final String key,label;final int score;const AccidentalItem(this.key,this.label,this.score);}
String solarCondition(double distance)=>distance<=17/60?'cazimi':distance<8.5?'combust':distance<17?'beams':'free';
List<AccidentalItem> accidental(Planet p,ChartData chart,{Map<String,int> weights=accidentalWeights,List<int> houses=accidentalHouses}){
 final sun=chart.planets.firstWhere((x)=>x.name=='Güneş');final out=<AccidentalItem>[];void add(String k,String label)=>out.add(AccidentalItem(k,label,weights[k]??0));
 final h=houseOf(p.longitude,chart.houses);out.add(AccidentalItem('house','Ev $h',houses[h-1]));
 final i=classicalNames.indexOf(p.name);if(i<0)return out;
 if(i>=2){if(p.speed.abs()<0.0001){out.add(const AccidentalItem('station','Durağan',0));}else{add(p.speed<0?'retro':'direct',p.speed<0?'Retrograd':'Direkt');}}
 if(p.speed.abs()>=0.0001){final fast=p.speed.abs()>meanSpeeds[i];add(fast?'fast':'slow',fast?'Ortalamanın üzerinde hız':'Ortalamanın altında/eşit hız');}
 if(i!=0){final d=separation(p.longitude,sun.longitude);final raw=solarCondition(d);final k=raw=='combust'&&norm(p.longitude)~/30!=norm(sun.longitude)~/30?'beams':raw;add(k,{'cazimi':'Cazimi','combust':'Yanık','beams':'Güneş ışınları altında','free':'Işınlardan uzak'}[k]!);final east=norm(p.longitude-sun.longitude);if(i==1){if(east!=0&&east!=180)add(east<180?'waxing':'waning',east<180?'Büyüyen Ay':'Küçülen Ay');}else if(east!=0&&east!=180){final oriental=east>180;final preferred=i>=4?oriental:!oriental;add(preferred?'oriental':'occidental',oriental?'Oriental (sabah)':'Occidental (akşam)');}}
 return out;
}
