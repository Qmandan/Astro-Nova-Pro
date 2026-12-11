import 'dart:math' as math;

/// Continuous lift of a wrapped angle using fixed chronological anchors.
/// Correctness is conditional on the supplied absolute speed bound (deg/day).
/// Queries are order-independent, including bisection's nonchronological calls.
class ContinuousLongitude {
 final DateTime start,end;
 final double Function(DateTime) longitude;
 final double speedBound;
 final anchors=<DateTime>[];
 final values=<double>[];
 ContinuousLongitude(this.start,this.end,this.longitude,{required this.speedBound}){
  if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366)||!speedBound.isFinite||speedBound<=0)throw ArgumentError('Invalid longitude interval');
  final step=math.min(86400000000.0,90/speedBound*86400000000).floor();
  if(step<1||end.difference(start).inMicroseconds/step>200000)throw ArgumentError('Longitude sampling budget exceeded');
  var t=start;
  anchors.add(t);values.add(_at(t));
  while(t.isBefore(end)){
   final remaining=end.difference(t).inMicroseconds;
   final next=t.add(Duration(microseconds:math.min(step,remaining)));
   values.add(values.last+_delta(t,next));
   anchors.add(next);t=next;
  }
 }
 double _at(DateTime t){
  final x=longitude(t);
  if(!x.isFinite)throw StateError('Invalid longitude');
  return x%360;
 }
 double _delta(DateTime a,DateTime b){
  final x=(_at(b)-_at(a)+180)%360-180;
  final limit=speedBound*b.difference(a).inMicroseconds/86400000000;
  if(x.abs()>limit+1e-7)throw StateError('Longitude speed bound exceeded');
  return x;
 }
 double at(DateTime t){
  if(!t.isUtc||t.isBefore(start)||t.isAfter(end))throw ArgumentError('Outside longitude interval');
  var lo=0,hi=anchors.length-1;
  while(lo<hi){
   final m=(lo+hi+1)~/2;
   if(anchors[m].isAfter(t)){hi=m-1;}else{lo=m;}
  }
  return values[lo]+_delta(anchors[lo],t);
 }
}
