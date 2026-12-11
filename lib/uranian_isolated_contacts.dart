import 'dart:math' as math;
import 'uranian_contacts.dart';
import 'uranian_station_isolation.dart';

/// Conditional on exact residual/speed and valid interval acceleration bounds.
/// Rejects any station bracket that might contain a contact.
List<UranianContact> isolatedContacts(DateTime start,DateTime end,double Function(DateTime) residual,double Function(DateTime) speed,(double,double) Function(DateTime,DateTime) accelerationRange,{required double dial,double orb=0}){
 if(!const [11.25,22.5,45.0,90.0,180.0,360.0].contains(dial)||!orb.isFinite||orb<0||orb>=dial/2)throw ArgumentError('Invalid dial or orb');
 final isolation=isolateStations(start,end,speed,accelerationRange);
 if(!isolation.complete)throw StateError('Unresolved stations');
 final hits=<UranianContact>[];
 var cursor=start;
 for(final (a,b) in isolation.brackets){
  if(a.isBefore(cursor))throw StateError('Overlapping station brackets');
  if(a.isAfter(cursor))hits.addAll(uranianContacts(cursor,a,residual,dial:dial,orb:orb));
  if(a!=b){
   final x=residual(a),y=residual(b);
   final (lo,hi)=accelerationRange(a,b);
   final dt=b.difference(a).inMicroseconds/86400000000;
   final reach=(speed(a).abs()+math.max(lo.abs(),hi.abs())*dt)*dt;
   if(!x.isFinite||!y.isFinite||!reach.isFinite)throw StateError('Invalid station residual');
   final low=math.min(x,y)-reach,high=math.max(x,y)+reach;
   for(final offset in <double>{0,-orb,orb}){
    if(((low-offset)/dial).ceil()<=((high-offset)/dial).floor())throw StateError('Possible contact inside station bracket');
   }
  }
  cursor=b;
 }
 if(cursor.isBefore(end))hits.addAll(uranianContacts(cursor,end,residual,dial:dial,orb:orb));
 final seen=<String>{};
 return List.unmodifiable(hits.where((h)=>seen.add('${h.utc.microsecondsSinceEpoch}:${h.level}')));
}
