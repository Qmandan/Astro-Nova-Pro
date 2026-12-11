/// A sampled station search is not a proof of completeness.
/// A conservative acceleration bound (degrees/day²) can certify intervals
/// with no zero of the equation speed. Unresolved intervals remain explicit.
class StationScan {
 final List<DateTime> stations;
 final List<(DateTime,DateTime)> unresolved;
 StationScan(this.stations,this.unresolved);
 bool get certified=>unresolved.isEmpty;
}
StationScan scanEquationStations(DateTime start,DateTime end,double Function(DateTime) speed,{required double accelerationBound,Duration resolution=const Duration(seconds:1),int budget=200000,double speedErrorBound=0}){
 if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366)||!accelerationBound.isFinite||accelerationBound<=0||resolution.inMicroseconds<1||budget<2||!speedErrorBound.isFinite||speedErrorBound<0)throw ArgumentError('Geçersiz tarama sınırı');
 final cache=<DateTime,double>{};
 final roots=<DateTime>{};
 final unresolved=<(DateTime,DateTime)>[];
 double at(DateTime t)=>cache.putIfAbsent(t,(){final v=speed(t);if(!v.isFinite)throw StateError('Geçersiz denklem hızı');return v;});
 void scan(DateTime a,DateTime b){
  final needed=(cache.containsKey(a)?0:1)+(cache.containsKey(b)?0:1);
  if(cache.length+needed>budget){unresolved.add((a,b));return;}
  final x=at(a),y=at(b);
  final dt=b.difference(a).inMicroseconds;
  final bound=accelerationBound*dt/86400000000;
  if((x-y).abs()>bound+2*speedErrorBound+1e-12)throw StateError('İvme sınırı ihlal edildi');
  if(x.abs()>bound+speedErrorBound||y.abs()>bound+speedErrorBound)return;
  // Opposite endpoint signs require subdivision. Same-sign endpoints
  // can exclude zero when their combined distance exceeds the bound.
  if((x>speedErrorBound&&y>speedErrorBound||x< -speedErrorBound&&y< -speedErrorBound)&&x.abs()+y.abs()>bound+2*speedErrorBound)return;
  if(speedErrorBound==0&&x==0)roots.add(a);
  if(speedErrorBound==0&&y==0)roots.add(b);
  if(dt<=resolution.inMicroseconds){
   if((x>speedErrorBound&&y< -speedErrorBound)||(x< -speedErrorBound&&y>speedErrorBound))roots.add(a.add(Duration(microseconds:dt~/2)));
   // Even a sign change cannot prove uniqueness with only a Lipschitz bound.
   unresolved.add((a,b));return;
  }
  final m=a.add(Duration(microseconds:dt~/2));
  scan(a,m);scan(m,b);
 }
 scan(start,end);
 final sorted=roots.where((t)=>t.isAfter(start)&&t.isBefore(end)).toList()..sort();
 return StationScan(List.unmodifiable(sorted),List.unmodifiable(unresolved));
}
