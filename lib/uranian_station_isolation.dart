/// Conditional root isolation: supplied acceleration intervals must enclose
/// the true acceleration throughout each queried interval, not just samples.
/// Speed must be exact for this solver's uniqueness claims.
class StationIsolation {
 final List<(DateTime,DateTime)> brackets;
 final List<(DateTime,DateTime)> unresolved;
 StationIsolation(this.brackets,this.unresolved);
 bool get complete=>unresolved.isEmpty;
}
StationIsolation isolateStations(DateTime start,DateTime end,double Function(DateTime) speed,(double,double) Function(DateTime,DateTime) accelerationRange,{int budget=200000,Duration resolution=const Duration(seconds:1)}){
 if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366)||budget<2||resolution.inMicroseconds<1)throw ArgumentError('Invalid isolation interval');
 final roots=<(DateTime,DateTime)>[];
 final unknown=<(DateTime,DateTime)>[];
 final exact=<DateTime>{};
 final cache=<DateTime,double>{};
 double at(DateTime t)=>cache.putIfAbsent(t,(){final v=speed(t);if(!v.isFinite)throw StateError('Invalid speed');return v;});
 void scan(DateTime a,DateTime b){
  final needed=(cache.containsKey(a)?0:1)+(cache.containsKey(b)?0:1);
  if(cache.length+needed>budget){unknown.add((a,b));return;}
  final x=at(a),y=at(b);
  final (lo,hi)=accelerationRange(a,b);
  if(!lo.isFinite||!hi.isFinite||lo>hi)throw StateError('Invalid acceleration enclosure');
  final dt=b.difference(a).inMicroseconds;
  final days=dt/86400000000;
  if(y-x<lo*days-1e-12||y-x>hi*days+1e-12)throw StateError('Acceleration enclosure violated');
  final bound=(lo.abs()>hi.abs()?lo.abs():hi.abs())*days;
  if(x.abs()>bound||y.abs()>bound)return;
  if(lo>0||hi<0){
   if(x==0){exact.add(a);return;}
   if(y==0){exact.add(b);return;}
   if((x>0)==(y>0))return;
   if(dt<=resolution.inMicroseconds){roots.add((a,b));return;}
  }
  if(dt<=resolution.inMicroseconds){unknown.add((a,b));return;}
  final m=a.add(Duration(microseconds:dt~/2));
  scan(a,m);scan(m,b);
 }
 scan(start,end);
 roots.addAll(exact.map((t)=>(t,t)));
 roots.sort((a,b)=>a.$1.compareTo(b.$1));
 return StationIsolation(List.unmodifiable(roots),List.unmodifiable(unknown));
}
