import 'primary_directions.dart';
/// True solar right-ascension key: one ephemeris day corresponds to one year.
/// Daily samples are unwrapped and linearly interpolated; not a certified
/// implementation of any commercial program's dynamic key.
class SolarDirectionKey {
 final List<double> arcs;
 SolarDirectionKey(List<double> rightAscensions):arcs=_unwrap(rightAscensions);
 static List<double> _unwrap(List<double> values){
  if(values.length<2||values.any((v)=>!v.isFinite))throw ArgumentError('Güneş verisi geçersiz');
  final out=<double>[0];
  for(var i=1;i<values.length;i++){
   final step=norm(values[i]-values[i-1]);
   if(step<=0||step>2)throw ArgumentError('Güneş hareketi geçersiz');
   out.add(out.last+step);
  }
  return List.unmodifiable(out);
 }
 double? age(double arc){
  if(!arc.isFinite||arc<0)throw ArgumentError('Geçersiz yay');
  if(arc>arcs.last)return null;
  if(arc==0)return 0;
  var lo=0,hi=arcs.length-1;
  while(hi-lo>1){final mid=(lo+hi)~/2;if(arcs[mid]<arc){lo=mid;}else{hi=mid;}}
  return lo+(arc-arcs[lo])/(arcs[hi]-arcs[lo]);
 }
}
