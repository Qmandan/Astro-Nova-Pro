/// Continuous, unwrapped equation residual in degrees.
/// Caller must supply every turning point; no claim of completeness otherwise.
enum UranianContactKind { exact, ingress, egress, tangent, boundary }

class UranianContact {
 final DateTime utc;
 final double level;
 final UranianContactKind kind;
 UranianContact(this.utc,this.level,{this.kind=UranianContactKind.exact});
}
List<UranianContact> uranianContacts(DateTime start,DateTime end,double Function(DateTime) residual,{required double dial,double orb=0,List<DateTime> stations=const []}){
 if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366)||!const [11.25,22.5,45.0,90.0,180.0,360.0].contains(dial)||!orb.isFinite||orb<0||orb>=dial/2)throw ArgumentError('Geçersiz temas aralığı');
 if(stations.any((t)=>!t.isUtc||!t.isAfter(start)||!t.isBefore(end)))throw ArgumentError('Geçersiz dönüş noktası');
 final cuts=[start,...stations.toSet().toList()..sort(),end];
 double at(DateTime t){final v=residual(t);if(!v.isFinite)throw StateError('Geçersiz denklem koordinatı');return v;}
 final result=<UranianContact>[];
 final seen=<String,int>{};
 void add(DateTime t,double level,UranianContactKind kind){
  final key='${t.microsecondsSinceEpoch}:$level';
  final index=seen[key];
  if(index==null){seen[key]=result.length;result.add(UranianContact(t,level,kind:kind));}
  else if(result[index].kind!=kind){result[index]=UranianContact(t,level,kind:UranianContactKind.tangent);}
 }
 for(var i=0;i<cuts.length-1;i++){
  final a=cuts[i],b=cuts[i+1],x=at(a),y=at(b);
  if(x==y)throw StateError('Sabit veya doğrulanmamış denklem aralığı');
  final low=x<y?x:y,high=x<y?y:x;
  for(final offset in <double>{0,-orb,orb}){
   final first=((low-offset)/dial).ceil(),last=((high-offset)/dial).floor();
   if(last-first>100000)throw StateError('Çok fazla temas; aralığı daraltın');
   for(var k=first;k<=last;k++){
    final level=k*dial+offset;
    final kind=offset==0?UranianContactKind.exact:((offset<0)==(y>x)?UranianContactKind.ingress:UranianContactKind.egress);
    if(x==level){add(a,level,a==start&&offset!=0?UranianContactKind.boundary:kind);continue;}
    if(y==level){add(b,level,b==end&&offset!=0?UranianContactKind.boundary:kind);continue;}
    var lo=a,hi=b;
    while(hi.difference(lo).inMicroseconds>1000000){
     final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
     final z=at(m);
     if(z==level){lo=m;hi=m;break;}
     if((z<level)==(x<level)){lo=m;}else{hi=m;}
    }
    add(hi,level,kind);
   }
  }
 }
 result.sort((a,b)=>a.utc.compareTo(b.utc));
 return List.unmodifiable(result);
}
