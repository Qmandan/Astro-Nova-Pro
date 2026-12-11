import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_contacts.dart';
import '../lib/uranian_station_scan.dart';
import '../lib/uranian_station_regions.dart';
import '../lib/uranian_station_refinement.dart';

void main(){
 for(final scenario in [
  ('Merkür',DateTime.utc(2024,3,15),DateTime.utc(2024,5,15)),
  ('Venüs',DateTime.utc(2023,6,15),DateTime.utc(2023,10,15)),
  ('Mars',DateTime.utc(2022,9,15),DateTime.utc(2023,3,15)),
  ('Merkür-Güneş',DateTime.utc(2024,3,15),DateTime.utc(2024,5,15))
 ]){
 test('Real ${scenario.$1} retrograde loop contacts agree with dense reference',(){
  final engine=Predictive(Ephemeris(),38.42,27.14,'P');
  final start=scenario.$2,end=scenario.$3;
  final mixed=scenario.$1=='Merkür-Güneş';
  double longitude(DateTime t){
   final p=engine.at(t).planets;
   final x=p.singleWhere((p)=>p.name==(mixed?'Merkür':scenario.$1)).longitude;
   return mixed?(x-p.singleWhere((p)=>p.name=='Güneş').longitude+360)%360:x;
  }
  double speed(DateTime t){
   final p=engine.at(t).planets;
   final x=p.singleWhere((p)=>p.name==(mixed?'Merkür':scenario.$1)).speed;
   return mixed?x-p.singleWhere((p)=>p.name=='Güneş').speed:x;
  }
  final origin=longitude(start);
  final stations=<DateTime>[];
  var a=start;var x=speed(a);
  for(var b=start.add(const Duration(minutes:30));!b.isAfter(end);b=b.add(const Duration(minutes:30))){
   final y=speed(b);
   if(x*y<0){
    var lo=a,hi=b;
    while(hi.difference(lo).inMicroseconds>1000000){
     final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
     if((speed(m)>0)==(x>0)){lo=m;}else{hi=m;}
    }
    stations.add(hi);
   }
   a=b;x=y;
  }
  expect(stations.length,greaterThanOrEqualTo(2));
  // Empirical bounds for this test window only, not certified ephemeris bounds.
  final estimatedByBound=<double,List<DateTime>>{};
  for(final bound in [1.0,2.0,5.0]){
   final estimates=estimatedByBound[bound]=<DateTime>[];
   final scan=scanEquationStations(start,end,speed,accelerationBound:bound,speedErrorBound:0.00001,resolution:const Duration(seconds:1));
   final regions=stationRegions(scan.unresolved);
   for(final (a,b) in regions){print('MERCURY_REGION bound=$bound start=$a end=$b seconds=${b.difference(a).inMicroseconds/1000000} left=${speed(a)} right=${speed(b)}');}
   expect(regions.length,stations.length);
   for(var i=0;i<regions.length;i++){
    final (lo,hi)=regions[i];
    final estimate=estimateStation(lo,hi,speed);
    expect(estimate,isNotNull);
    expect(estimate!.difference(stations[i]).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
    estimates.add(estimate!);
    print('MERCURY_ESTIMATE bound=$bound utc=$estimate');
   }
   for(final station in stations){
    expect(scan.unresolved.any((r)=>!r.$2.isBefore(station.subtract(const Duration(seconds:2)))&&!r.$1.isAfter(station.add(const Duration(seconds:2)))),isTrue,reason:'Uncovered Mercury reversal $station bound=$bound');
   }
   print('MERCURY_ADAPTIVE bound=$bound candidates=${scan.stations.length} unresolved=${scan.unresolved.length} certified=${scan.certified}');
  }
  final target=longitude(stations.first)-signed(longitude(stations.first)-longitude(stations.last))/2;
  print('REAL_LOOP start=${longitude(start)} end=${longitude(end)} target=$target stations=${stations.map((t)=>'$t:${longitude(t)}').join(",")}');
  double residual(DateTime t)=>signed(longitude(t)-origin)+origin-target;
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   final actual=uranianContacts(start,end,residual,dial:dial,stations:stations);
   final reference=<DateTime>[];
   var left=start;var v=residual(left);
   for(var right=start.add(const Duration(minutes:5));!right.isAfter(end);right=right.add(const Duration(minutes:5))){
    final w=residual(right);
    final low=v<w?v:w,high=v<w?w:v;
    for(var k=(low/dial).ceil();k<=(high/dial).floor();k++){
     final level=k*dial;
     if(v==level){reference.add(left);continue;}
     if(w==level){reference.add(right);continue;}
     var lo=left,hi=right;
     while(hi.difference(lo).inMicroseconds>100000){
      final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
      if((residual(m)<level)==(v<level)){lo=m;}else{hi=m;}
     }
     reference.add(hi);
    }
    left=right;v=w;
   }
   final expected=reference.toSet().toList()..sort();
   print('REAL_REFERENCE dial=$dial count=${expected.length} actual=${actual.length}');
   // A moving relative equation need not cross the chosen level twice
   // within the observation window. Compare the complete reference count.
   expect(expected,isNotEmpty);
   expect(actual.length,expected.length,reason:'dial $dial');
   for(var i=0;i<expected.length;i++){
    expect(actual[i].utc.difference(expected[i]).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
   }
   for(final entry in estimatedByBound.entries){
    final automatic=uranianContacts(start,end,residual,dial:dial,stations:entry.value);
    expect(automatic.length,expected.length,reason:'automatic dial $dial bound ${entry.key}');
    for(var i=0;i<expected.length;i++){
     expect(automatic[i].utc.difference(expected[i]).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
    }
    print('AUTO_CONTACT dial=$dial bound=${entry.key} contacts=${automatic.length}');
   }
   print('REAL_CONTACT dial=$dial stations=${stations.length} contacts=${actual.length}');
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:10)));
 }
}
