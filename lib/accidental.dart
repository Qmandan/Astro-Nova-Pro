import 'analysis.dart';
import 'classical.dart';
import 'ephemeris.dart';
const accidentalWeights=<String,int>{'direct':4,'retro':-5,'fast':2,'slow':-2,'cazimi':5,'combust':-5,'beams':-4,'free':5,'oriental':2,'occidental':-2,'waxing':2,'waning':-2,'beneficConjunction':5,'beneficTrine':4,'beneficSextile':3,'maleficConjunction':-5,'maleficOpposition':-4,'maleficSquare':-3,'northNode':4,'southNode':-4,'besieged':-5,'regulus':6,'spica':5,'algol':-5};
// Lilly, Christian Astrology (1647), pp. 57, 61, 65, 69, 72, 76, 80. Arcseconds per day.
const meanSpeeds=[3548/3600,47436/3600,3548/3600,3548/3600,1887/3600,299/3600,121/3600];
const accidentalHouses=[5,3,1,4,3,-2,4,-2,2,5,4,-5];
class AccidentalItem {final String key,label;final int score;const AccidentalItem(this.key,this.label,this.score);}
String solarCondition(double distance)=>distance<=17/60?'cazimi':distance<8.5?'combust':distance<17?'beams':'free';
List<AccidentalItem> accidental(Planet p,ChartData chart,{Map<String,int> weights=accidentalWeights,List<int> houses=accidentalHouses,Map<String,double> stars=const {},double cuspOrb=0,Map<String,double> starOrbs=lillyStarOrbs}){
 final sun=chart.planets.firstWhere((x)=>x.name=='Güneş');final out=<AccidentalItem>[];void add(String k,String label)=>out.add(AccidentalItem(k,label,weights[k]??0));
 final h=accidentalHouse(p.longitude,chart.houses,cuspOrb:cuspOrb);out.add(AccidentalItem('house','Ev $h',houses[h-1]));
 final i=classicalNames.indexOf(p.name);if(i<0)return out;
 if(i>=2){if(p.speed.abs()<0.0001){out.add(const AccidentalItem('station','Durağan',0));}else{add(p.speed<0?'retro':'direct',p.speed<0?'Retrograd':'Direkt');}}
 if(p.speed.abs()>=0.0001){final fast=p.speed.abs()>meanSpeeds[i];add(fast?'fast':'slow',fast?'Ortalamanın üzerinde hız':'Ortalamanın altında/eşit hız');}
 if(i!=0){final d=separation(p.longitude,sun.longitude);final raw=solarCondition(d);final k=raw=='combust'&&norm(p.longitude)~/30!=norm(sun.longitude)~/30?'beams':raw;add(k,{'cazimi':'Cazimi','combust':'Yanık','beams':'Güneş ışınları altında','free':'Işınlardan uzak'}[k]!);out.addAll(solarPhaseDignity(p,sun,weights:weights));}
 out.addAll(accidentalContacts(p,chart.planets,weights:weights));
 out.addAll(accidentalStars(p,stars,weights:weights,orbs:starOrbs));
 return out;
}

 // Partile convention: equal integer zodiac degrees, not a broad orb.
 List<AccidentalItem> accidentalContacts(Planet p,List<Planet> planets,{Map<String,int> weights=accidentalWeights}){
 final out=<AccidentalItem>[];
 void add(String k,String label)=>out.add(AccidentalItem(k,label,weights[k]??0));
 final degree=norm(p.longitude).floor();
 for(final q in planets){
 if(q.name==p.name)continue;
 final d=separation(degree.toDouble(),norm(q.longitude).floorToDouble());
 if(q.name=='Kuzey Ay Düğümü'){if(d==0)add('northNode','Kuzey Ay Düğümü partil kavuşum');if(d==180)add('southNode','Güney Ay Düğümü partil kavuşum');continue;}
 final benefic=['Venüs','Jüpiter'].contains(q.name);
 final malefic=['Mars','Satürn'].contains(q.name);
 final k=benefic?{0:'beneficConjunction',120:'beneficTrine',60:'beneficSextile'}[d.toInt()]:malefic?{0:'maleficConjunction',180:'maleficOpposition',90:'maleficSquare'}[d.toInt()]:null;
 if(k!=null)add(k,'${q.name} partil ${d.toInt()}°');
 }
 final mars=planets.where((q)=>q.name=='Mars'),saturn=planets.where((q)=>q.name=='Satürn');
 if(!['Mars','Satürn'].contains(p.name)&&mars.isNotEmpty&&saturn.isNotEmpty){
 final a=norm(mars.first.longitude),b=norm(saturn.first.longitude),x=norm(p.longitude);
 if(a~/30==b~/30&&x~/30==a~/30&&((a<x&&x<b)||(b<x&&x<a)))add('besieged','Mars ve Satürn arasında kuşatılmış');
 }
 return out;
 }

const lillyStarOrbs=<String,double>{'regulus':6,'spica':5,'algol':5};
const narrowStarOrbs=<String,double>{'regulus':1,'spica':1,'algol':1};
List<AccidentalItem> accidentalStars(Planet p,Map<String,double> stars,{Map<String,int> weights=accidentalWeights,double orb=1,Map<String,double>? orbs}){
 if(!orb.isFinite||orb<0||orb>6)throw ArgumentError('Geçersiz yıldız orb değeri');
 final out=<AccidentalItem>[];
 for(final e in const {'regulus':'Regulus','spica':'Spica','algol':'Algol'}.entries){
 final l=stars[e.key];
 if(l==null)continue;
 if(!l.isFinite)throw ArgumentError('Geçersiz yıldız konumu');
 final limit=orbs?[e.key]??orb;
 if(!limit.isFinite||limit<0||limit>6)throw ArgumentError('Geçersiz yıldız orb değeri');
 if(separation(p.longitude,l)<=limit)out.add(AccidentalItem(e.key,'${e.value} kavuşumu',weights[e.key]??0));
 }
 return out;
}

int accidentalHouse(double longitude,List<double> cusps,{double cuspOrb=0}){
 if(!cuspOrb.isFinite||cuspOrb<0||cuspOrb>5)throw ArgumentError('Ev başlangıcı orb değeri geçersiz');
 final h=houseOf(longitude,cusps);
 final next=h%12;
 final distance=norm(cusps[next]-longitude);
 return cuspOrb>0&&distance<=cuspOrb?next+1:h;
}

List<AccidentalItem> solarPhaseDignity(Planet p,Planet sun,{Map<String,int> weights=accidentalWeights}){
 final i=classicalNames.indexOf(p.name);
 if(i<=0)return [];
 final east=norm(p.longitude-sun.longitude);
 if(east<1e-9||360-east<1e-9||(east-180).abs()<1e-9)return [];
 if(i==1){
 final k=east<180?'waxing':'waning';
 return [AccidentalItem(k,east<180?'Büyüyen Ay':'Küçülen Ay',weights[k]??0)];
 }
 final oriental=east>180;
 final preferred=i>=4?oriental:!oriental;
 final k=preferred?'oriental':'occidental';
 return [AccidentalItem(k,oriental?'Oriental (sabah)':'Occidental (akşam)',weights[k]??0)];
}

class AccidentalSummary {
 final List<AccidentalItem> items;
 final bool starsComplete;
 AccidentalSummary(Iterable<AccidentalItem> items,{required this.starsComplete}):items=List.unmodifiable(items);
 int get positive=>items.where((x)=>x.score>0).fold<int>(0,(s,x)=>s+x.score);
 int get negative=>items.where((x)=>x.score<0).fold<int>(0,(s,x)=>s+x.score);
 int get net=>positive+negative;
}
AccidentalSummary summarizeAccidental(Planet p,ChartData chart,{Map<String,int> weights=accidentalWeights,List<int> houses=accidentalHouses,Map<String,double> stars=const {},double cuspOrb=0,Map<String,double> starOrbs=lillyStarOrbs}){
 return AccidentalSummary(accidental(p,chart,weights:weights,houses:houses,stars:stars,cuspOrb:cuspOrb,starOrbs:starOrbs),starsComplete:['regulus','spica','algol'].every((k)=>stars[k]?.isFinite==true));
}

class AccidentalRank {
 final String planet;
 final int rank;
 final AccidentalSummary summary;
 const AccidentalRank(this.planet,this.rank,this.summary);
}
List<AccidentalRank> rankAccidental(Map<String,AccidentalSummary> scores,{bool allowIncomplete=false}){
 if(!allowIncomplete&&scores.values.any((s)=>!s.starsComplete))throw StateError('Sabit yıldız verileri eksik; kesin sıralama yapılamaz.');
 final entries=scores.entries.toList()..sort((a,b){
 final c=b.value.net.compareTo(a.value.net);
 return c!=0?c:a.key.compareTo(b.key);
 });
 final out=<AccidentalRank>[];
 for(var i=0;i<entries.length;i++){
 final rank=i>0&&entries[i].value.net==entries[i-1].value.net?out.last.rank:i+1;
 out.add(AccidentalRank(entries[i].key,rank,entries[i].value));
 }
 return out;
}
