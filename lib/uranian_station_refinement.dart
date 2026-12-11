/// Numerical estimate only: opposite signs imply a crossing for continuous
/// speed, but neither uniqueness nor accuracy beyond the speed error model.
DateTime? estimateStation(DateTime a,DateTime b,double Function(DateTime) speed){
 if(!a.isUtc||!b.isUtc||!b.isAfter(a))throw ArgumentError('Invalid interval');
 double at(DateTime t){final v=speed(t);if(!v.isFinite)throw StateError('Invalid speed');return v;}
 final x=at(a),y=at(b);
 if(x==0)return a;
 if(y==0)return b;
 if((x>0)==(y>0))return null;
 while(b.difference(a).inMicroseconds>100000){
  final m=a.add(Duration(microseconds:b.difference(a).inMicroseconds~/2));
  final v=at(m);
  if(v==0)return m;
  if((v>0)==(x>0)){a=m;}else{b=m;}
 }
 return a.add(Duration(microseconds:b.difference(a).inMicroseconds~/2));
}
