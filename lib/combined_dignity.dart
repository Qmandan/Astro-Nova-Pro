import 'custom_bounds.dart';
import 'accidental.dart';
import 'classical.dart';
import 'ephemeris.dart';
import 'pro_analysis.dart';

List<AccidentalItem> essentialDignityItems(Planet p,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus}){
 if(!classicalNames.contains(p.name))throw ArgumentError('Klasik gezegen gerekli');
 final s=signOf(p.longitude);
 final out=<AccidentalItem>[];
 void add(String key,String label,int score)=>out.add(AccidentalItem(key,label,score));
 if(rulers[s]==p.name)add('domicile','Yöneticilik',5);
 if(exaltations[s]==p.name)add('exaltation','Yücelim',4);
 if(triplicityRuler(p.longitude,day:day,profile:profile)==p.name)add('triplicity','Üçlü yöneticilik',3);
 if(boundRuler(p.longitude,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary)==p.name)add('bound','Term',2);
 if(faceRuler(p.longitude)==p.name)add('face','Dekan',1);
 if(out.isEmpty)add('peregrine','Peregrin',-5);
 if(rulers[(s+6)%12]==p.name)add('detriment','Zararda',-5);
 if(exaltations[(s+6)%12]==p.name)add('fall','Düşüşte',-4);
 return out;
}
class CombinedDignity {
 final List<AccidentalItem> essential;
 final AccidentalSummary accidental;
 CombinedDignity(Iterable<AccidentalItem> essential,this.accidental):essential=List.unmodifiable(essential);
 int get essentialNet=>essential.fold<int>(0,(s,x)=>s+x.score);
 int get net=>essentialNet+accidental.net;
 bool get starsComplete=>accidental.starsComplete;
}
CombinedDignity combinedDignity(Planet p,ChartData chart,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus,Map<String,double> stars=const {},double cuspOrb=0,Map<String,double> starOrbs=lillyStarOrbs}){
 return CombinedDignity(essentialDignityItems(p,day:day,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary,profile:profile),summarizeAccidental(p,chart,stars:stars,cuspOrb:cuspOrb,starOrbs:starOrbs));
}

class MutualReceptionEvidence {
 final Reception outgoing,incoming;
 const MutualReceptionEvidence(this.outgoing,this.incoming);
}
List<MutualReceptionEvidence> mutualReceptionEvidence(Planet p,List<Planet> planets,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus,ReceptionAspectPolicy policy=ReceptionAspectPolicy.unrestricted}){
 final rows=qualifiedReceptions(planets,day:day,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary,profile:profile,policy:policy);
 return [for(final a in rows.where((r)=>r.guest==p.name))
 for(final b in rows.where((r)=>r.guest==a.host&&r.host==a.guest))
 MutualReceptionEvidence(a,b)];
}
