import 'uranian_contacts.dart';
import 'uranian_station_scan.dart';

/// Only returns a complete contact list when the supplied motion bounds
/// exclude all unresolved stations. Bounds must be independently justified.
List<UranianContact> verifiedMonotonicContacts(DateTime start,DateTime end,double Function(DateTime) residual,double Function(DateTime) speed,{required double dial,double orb=0,required double accelerationBound,required double speedErrorBound,int budget=200000}){
 final scan=scanEquationStations(start,end,speed,accelerationBound:accelerationBound,speedErrorBound:speedErrorBound,budget:budget);
 if(!scan.certified||scan.stations.isNotEmpty){
  throw StateError('Dönüş noktaları doğrulanamadı; kesin temas listesi eksiksiz kabul edilemez.');
 }
 return uranianContacts(start,end,residual,dial:dial,orb:orb);
}
