import 'uranian_contacts.dart';
import 'uranian_station_scan.dart';
import 'uranian_station_regions.dart';
import 'uranian_station_refinement.dart';

/// Numerical results only. Regions are retained even when a root is estimated.
class AutomaticUranianContacts {
 final List<UranianContact> contacts;
 final List<DateTime> estimatedStations;
 final List<(DateTime,DateTime)> uncertaintyRegions;
 const AutomaticUranianContacts(this.contacts,this.estimatedStations,this.uncertaintyRegions);
 // Empirical bounds and sampled speeds do not certify completeness.
 bool get certified=>false;
}
AutomaticUranianContacts automaticUranianContacts(DateTime start,DateTime end,
 double Function(DateTime) residual,double Function(DateTime) speed,
 {required double dial,required double accelerationBound,double speedErrorBound=0.00001,double orb=0,int budget=200000}){
 final scan=scanEquationStations(start,end,speed,accelerationBound:accelerationBound,speedErrorBound:speedErrorBound,budget:budget);
 final regions=stationRegions(scan.unresolved);
 final estimates=<DateTime>{...scan.stations};
 for(final (a,b) in regions){
  final t=estimateStation(a,b,speed);
  if(t==null)throw StateError('Çözülemeyen dönüş bölgesi: $a – $b');
  if(t.isAfter(start)&&t.isBefore(end))estimates.add(t);
 }
 // Avoid duplicate approximate cuts inside a consolidated region.
 final stations=estimates.where((t)=>!scan.stations.contains(t)||!regions.any((r)=>!t.isBefore(r.$1)&&!t.isAfter(r.$2))).toList();
 // Reinsert one numerical estimate per region, without claiming uniqueness.
 for(final (a,b) in regions){
  final t=estimateStation(a,b,speed)!;
  if(t.isAfter(start)&&t.isBefore(end)&&!stations.contains(t))stations.add(t);
 }
 stations.sort();
 return AutomaticUranianContacts(uranianContacts(start,end,residual,dial:dial,orb:orb,stations:stations),List.unmodifiable(stations),regions);
}
