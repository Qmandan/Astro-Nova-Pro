import 'ephemeris.dart';
double normalize(double x, double period) => ((x % period)+period)%period;
double dialDistance(double a,double b,double period){final d=normalize(a-b,period);return d>period/2?period-d:d;}
class Midpoint {
 final Planet a,b; final double longitude;
 Midpoint(this.a,this.b,this.longitude);
 double get opposite=>normalize(longitude+180,360);
}
List<Midpoint> midpoints(List<Planet> points){
 final result=<Midpoint>[];
 for(var i=0;i<points.length;i++){for(var j=i+1;j<points.length;j++){
 final a=points[i],b=points[j];if(!a.longitude.isFinite||!b.longitude.isFinite)throw ArgumentError('Geçersiz boylam');
 final d=normalize(b.longitude-a.longitude+180,360)-180;
 result.add(Midpoint(a,b,normalize(a.longitude+d/2,360)));
 }}return result;
}
class MidpointHit {final Planet point;final Midpoint midpoint;final double orb;MidpointHit(this.point,this.midpoint,this.orb);}
List<MidpointHit> midpointHits(List<Planet> points,List<Midpoint> pairs,{double dial=90,double orb=1,bool excludeMembers=true}){
 if(![11.25,22.5,45,90,180,360].contains(dial)||!orb.isFinite||orb<0||orb>dial/2)throw ArgumentError('Geçersiz kadran veya orb');
 final hits=<MidpointHit>[];
 for(final p in points){for(final m in pairs){if(excludeMembers&&(identical(p,m.a)||identical(p,m.b)))continue;
 final a=dialDistance(p.longitude,m.longitude,dial),b=dialDistance(p.longitude,m.opposite,dial);final d=a<b?a:b;
 if(d<=orb)hits.add(MidpointHit(p,m,d));}}
 hits.sort((a,b)=>a.orb.compareTo(b.orb));return hits;
}

// Compare midpoint axes, including their antipodes. Shared factors are retained.
class MidpointPairHit {
 final Midpoint first,second;
 final double orb;
 MidpointPairHit(this.first,this.second,this.orb);
}
Iterable<MidpointPairHit> midpointPairHits(List<Midpoint> pairs,{double dial=90,double orb=1}) sync* {
 if(![11.25,22.5,45,90,180,360].contains(dial)||!orb.isFinite||orb<0||orb>dial/2)throw ArgumentError('Geçersiz kadran veya orb');
 if(pairs.any((p)=>!p.longitude.isFinite))throw ArgumentError('Geçersiz boylam');
 for(var i=0;i<pairs.length;i++){
  for(var j=i+1;j<pairs.length;j++){
   final a=pairs[i],b=pairs[j];
   if((identical(a.a,b.a)&&identical(a.b,b.b))||(identical(a.a,b.b)&&identical(a.b,b.a)))continue;
   final direct=dialDistance(a.longitude,b.longitude,dial);
   final opposite=dialDistance(a.longitude,b.opposite,dial);
   final distance=direct<opposite?direct:opposite;
   if(distance<=orb)yield MidpointPairHit(a,b,distance);
  }
 }
}
