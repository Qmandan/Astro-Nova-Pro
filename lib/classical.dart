import 'custom_bounds.dart';
import 'analysis.dart';
import 'pro_analysis.dart';
import 'ephemeris.dart';
const classicalNames=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn'];
// Traditional Egyptian bounds, expressed as cumulative endpoints.
const egyptian=['5:6 3:12 2:20 4:25 6:30','3:8 2:14 5:22 6:27 4:30','2:6 5:12 3:17 4:24 6:30','4:7 3:13 2:19 5:26 6:30','5:6 3:11 6:18 2:24 4:30','2:7 3:17 5:21 4:28 6:30','6:6 2:14 5:21 3:28 4:30','4:7 3:11 2:19 5:24 6:30','5:12 3:17 2:21 6:26 4:30','2:7 5:14 3:22 6:26 4:30','2:7 3:13 5:20 4:25 6:30','3:12 5:16 2:19 4:28 6:30'];
const ptolemy=['5:6 3:14 2:21 4:26 6:30','3:8 2:15 5:22 6:24 4:30','2:7 5:13 3:20 4:26 6:30','4:6 5:13 2:20 3:27 6:30','5:6 2:13 6:19 3:25 4:30','2:7 3:13 5:18 6:24 4:30','6:6 3:11 2:16 5:24 4:30','4:6 3:13 5:21 2:27 6:30','5:8 3:14 2:19 6:25 4:30','3:6 2:12 5:19 6:25 4:30','6:6 2:12 3:20 5:25 4:30','3:8 5:14 2:20 4:25 6:30'];
// Lilly, Christian Astrology (1647), p.104; Houlding fig.1.
// Taurus Saturn endpoint printed 20 after 22: editorial normalization to 26.
const lillyBounds=['5:6 3:14 2:21 4:26 6:30','3:8 2:15 5:22 6:26 4:30','2:7 5:14 3:21 6:25 4:30','4:6 5:13 2:20 3:27 6:30','6:6 2:13 3:19 5:25 4:30','2:7 3:13 5:18 6:24 4:30','6:6 3:11 5:19 2:24 4:30','4:6 5:14 3:21 2:27 6:30','5:8 3:14 2:19 6:25 4:30','3:6 2:12 5:19 4:25 6:30','6:6 2:12 3:20 5:25 4:30','3:8 5:14 2:20 4:26 6:30'];
// Solar Fire 9 User Guide pp.454–455; independent compatibility profile.
const solarFireBounds=['5:6 3:14 2:21 4:26 6:30','3:8 2:15 5:22 6:26 4:30','2:7 5:14 3:21 6:25 4:30','4:6 5:13 2:20 3:27 6:30','6:6 2:13 3:19 5:25 4:30','2:7 3:13 5:18 6:24 4:30','6:6 3:11 5:19 2:24 4:30','4:6 5:14 3:21 2:27 6:30','5:8 3:14 2:19 6:25 4:30','3:6 2:12 5:19 4:25 6:30','6:6 2:12 3:20 5:25 4:30','3:8 5:14 2:20 4:26 6:30'];
enum BoundProfile { egyptian, legacyPtolemy, lilly1647, solarFirePtolemaic }
enum BoundSignBoundary { zeroBased, firstDegreePreviousSign }
String boundRuler(double longitude,{bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased}){if(customBounds!=null)return customBounds.ruler(longitude,boundary:boundary);final l=norm(longitude);final profile=boundProfile??(usePtolemy?BoundProfile.legacyPtolemy:BoundProfile.egyptian);for(final item in (profile==BoundProfile.solarFirePtolemaic?solarFireBounds:profile==BoundProfile.lilly1647?lillyBounds:profile==BoundProfile.legacyPtolemy?ptolemy:egyptian)[(boundary==BoundSignBoundary.firstDegreePreviousSign&&l%30<1)?(l~/30+11)%12:l~/30].split(' ')){final p=item.split(':');if((boundary==BoundSignBoundary.firstDegreePreviousSign&&l%30<1?29.0+l%30:l%30)<int.parse(p[1]))return classicalNames[int.parse(p[0])];}throw StateError('Sınır bulunamadı');}
String faceRuler(double longitude)=>classicalNames[[4,0,3,2,1,6,5][norm(longitude)~/10%7]];
List<String> triplicity(double longitude)=>[[0,5,6],[3,1,4],[6,2,5],[3,4,1]][signOf(longitude)%4].map((i)=>classicalNames[i]).toList();
enum TriplicityProfile { dorotheus, lilly }
String triplicityRuler(double longitude,{required bool day,TriplicityProfile profile=TriplicityProfile.dorotheus}){
 if(profile==TriplicityProfile.lilly&&signOf(longitude)%4==3)return 'Mars';
 return triplicity(longitude)[day?0:1];
}
double antiscia(double longitude)=>norm(180-longitude);
double contraAntiscia(double longitude)=>norm(360-longitude);
Map<String,int> essentialScores(double longitude,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus}){final s=signOf(longitude);final scores={for(final n in classicalNames)n:0};void add(String? n,int v){if(n!=null)scores[n]=scores[n]!+v;}add(rulers[s],5);add(exaltations[s],4);add(triplicityRuler(longitude,day:day,profile:profile),3);add(boundRuler(longitude,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary),2);add(faceRuler(longitude),1);return scores;}
List<String> mutualDomicile(List<Planet> planets){final p=planets.where((x)=>classicalNames.contains(x.name)).toList();return [for(var i=0;i<p.length;i++)for(var j=i+1;j<p.length;j++)if(rulers[signOf(p[i].longitude)]==p[j].name&&rulers[signOf(p[j].longitude)]==p[i].name)'${p[i].name} ↔ ${p[j].name}'];}

enum ReceptionDignity { domicile, exaltation, triplicity, bound, face }
class Reception {
 final String guest, host;
 final List<ReceptionDignity> dignities;
 const Reception(this.guest,this.host,this.dignities);
}
/// Dignity-based reception candidates; an aspect is not required by this function.
List<Reception> receptionCandidates(List<Planet> planets,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus}){
 final p=planets.where((x)=>classicalNames.contains(x.name)).toList();
 final result=<Reception>[];
 for(final guest in p){
  final l=guest.longitude;
  final owners=<ReceptionDignity,String?>{
   ReceptionDignity.domicile:rulers[signOf(l)],
   ReceptionDignity.exaltation:exaltations[signOf(l)],
   ReceptionDignity.triplicity:triplicityRuler(l,day:day,profile:profile),
   ReceptionDignity.bound:boundRuler(l,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary),
   ReceptionDignity.face:faceRuler(l),
  };
  for(final host in p){
   if(host.name==guest.name)continue;
   final d=owners.entries.where((e)=>e.value==host.name).map((e)=>e.key).toList();
   if(d.isNotEmpty)result.add(Reception(guest.name,host.name,List.unmodifiable(d)));
  }
 }
 return result;
}
bool isMutualReception(Reception r,List<Reception> all)=>all.any((x)=>x.guest==r.host&&x.host==r.guest);

enum ReceptionAspectPolicy { any, applyingOrExact, unrestricted }
const receptionOrbs=<int,double>{0:8,60:5,90:7,120:7,180:8};
int receptionScore(Reception r)=>r.dignities.fold(0,(sum,d)=>sum+5-d.index);
List<Aspect> receptionAspects(Reception r,List<Planet> planets,{Map<int,double> orbs=receptionOrbs}){
 final pair=planets.where((p)=>p.name==r.guest||p.name==r.host).toList();
 if(pair.length!=2)return [];
 return aspects(pair,{for(final e in orbs.entries)if(receptionOrbs.containsKey(e.key))e.key:e.value});
}
List<Reception> qualifiedReceptions(List<Planet> planets,{required bool day,bool usePtolemy=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus,ReceptionAspectPolicy policy=ReceptionAspectPolicy.applyingOrExact,Map<int,double> orbs=receptionOrbs}){
 final rows=receptionCandidates(planets,day:day,usePtolemy:usePtolemy,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary,profile:profile);
 if(policy==ReceptionAspectPolicy.unrestricted)return rows;
 return rows.where((r)=>receptionAspects(r,planets,orbs:orbs).any((a)=>policy==ReceptionAspectPolicy.any||a.phase=='Yaklaşan'||a.phase=='Kesin')).toList();
}
