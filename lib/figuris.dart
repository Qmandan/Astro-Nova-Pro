import 'custom_bounds.dart';
import 'analysis.dart';
import 'almuten.dart';
import 'classical.dart';
import 'pro_analysis.dart';
import 'ephemeris.dart';
class Syzygy {final DateTime utc;final double longitude;final bool newMoon;const Syzygy(this.utc,this.longitude,this.newMoon);}
// Search the last crossing of a multiple of 180 degrees in lunar elongation.
Syzygy prenatalSyzygy(DateTime birth, List<double> Function(DateTime) luminaries,{bool fullMoonSun=false,bool Function(DateTime)? moonAboveHorizon}) {
 double phase(DateTime t){final p=luminaries(t);return norm(p[1]-p[0]);}
 var hi=birth;var q=phase(hi);if(q%180<1e-9){final p=luminaries(hi);return Syzygy(hi,q<90?p[1]:(fullMoonSun||(moonAboveHorizon!=null&&!moonAboveHorizon(hi)))?p[0]:p[1],q<90);}
 for(var i=0;i<160;i++) {final lo=hi.subtract(const Duration(hours:6));final a=phase(lo);final step=norm(q-a);if(step>30)throw StateError('Ay fazı adımı geçersiz');final target=q<180?0.0:180.0; if(norm(q-target)<=step){var l=lo.millisecondsSinceEpoch,r=hi.millisecondsSinceEpoch;while(r-l>1000){final m=(l+r)~/2;final v=phase(DateTime.fromMillisecondsSinceEpoch(m,isUtc:true));if(norm(v-target)<90){r=m;}else{l=m;}}final t=DateTime.fromMillisecondsSinceEpoch(r,isUtc:true);final p=luminaries(t);return Syzygy(t,target==180&&(fullMoonSun||(moonAboveHorizon!=null&&!moonAboveHorizon(t)))?p[0]:p[1],target==0);}hi=lo;q=a;}
 throw StateError('Prenatal Syzygy bulunamadı');
}
// Start before the last event's one-second upper bracket.
Syzygy previousOtherSyzygy(Syzygy latest,List<double> Function(DateTime) luminaries,{bool fullMoonSun=false,bool Function(DateTime)? moonAboveHorizon}) {
 final other=prenatalSyzygy(latest.utc.subtract(const Duration(seconds:2)),luminaries,fullMoonSun:fullMoonSun,moonAboveHorizon:moonAboveHorizon);
 if(other.newMoon==latest.newMoon||!other.utc.isBefore(latest.utc))throw StateError('Önceki karşıt Syzygy bulunamadı');
 return other;
}
const defaultFigurisWeights=[5,4,3,2,1,7,6,12,6,3,9,7,1,10,5,4,11,8,2,3,2,1];
int figurisHouse(double longitude,List<double> cusps,{bool morinus=false}) {
 if(!morinus)return houseOf(longitude,cusps);
 final shifted=List.generate(12,(i)=>norm(cusps[i]-(i%3==0?5:3)));
 final spans=List.generate(12,(i)=>norm(shifted[(i+1)%12]-shifted[i]));
 if(spans.any((v)=>v<1e-9)||(spans.fold<double>(0,(a,b)=>a+b)-360).abs()>1e-7)throw StateError('Ev toleransları bu haritada geçersiz; Morinus toleransını kapatın.');
 return houseOf(longitude,shifted);
}
Map<String,List<int>> figurisScores(ChartData c,Syzygy sy,PlanetHour hour,String dayRuler,List<int> w,{bool pt=false,bool morinus=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus}) {
 if(w.length!=22||!classicalNames.contains(dayRuler))throw ArgumentError('Puan profili geçersiz');
 final sun=c.planets.firstWhere((p)=>p.name=='Güneş').longitude,moon=c.planets.firstWhere((p)=>p.name=='Ay').longitude;
 final points=[sun,moon,c.asc,fortune(c.asc,sun,moon,hour.day),sy.longitude];
 final out=<String,List<int>>{};
 for(final p in c.planets.where((p)=>classicalNames.contains(p.name))){final parts=<int>[];for(final x in points){final s=signOf(x);final rs=[rulers[s],morinus&&s==5?null:exaltations[s],triplicityRuler(x,day:hour.day,profile:profile),boundRuler(x,usePtolemy:pt,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary),faceRuler(x)];parts.add(List.generate(5,(i)=>rs[i]==p.name?w[i]:0).fold<int>(0,(a,b)=>a+b));}parts.add(w[7+figurisHouse(p.longitude,c.houses,morinus:morinus)-1]);parts.add(p.name==dayRuler?w[5]:0);parts.add(p.name==hour.ruler?w[6]:0);final arc=norm(sun-p.longitude);parts.add(['Mars','Jüpiter','Satürn'].contains(p.name)?(arc>40&&arc<80?w[19]:arc>30&&arc<100?w[20]:arc>18&&arc<120?w[21]:0):0);out[p.name]=parts;}return out;
}
