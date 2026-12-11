import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_station_scan.dart';

void main(){
 test('Native node reversals remain covered by adaptive station scan',(){
  final start=DateTime.utc(2024,1,1);
  final end=start.add(const Duration(days:30));
  for(final mode in LunarNodeMode.values){
   final engine=Predictive(Ephemeris(),38.42,27.14,'P',settings:EngineSettings(nodeMode:mode));
   double longitude(DateTime t)=>engine.at(t).planets.last.longitude;
   double speed(DateTime t)=>engine.at(t).planets.last.speed;
   double reference(DateTime t)=>signed(longitude(t.add(const Duration(minutes:15)))-longitude(t.subtract(const Duration(minutes:15))))*48;
   final scan=scanEquationStations(start,end,speed,accelerationBound:10,resolution:const Duration(minutes:1));
   for(final candidate in scan.stations){
    final values=<String>[];
    for(final minutes in [1,5,15,30,60,180]){
     final h=Duration(minutes:minutes);
     final a=candidate.subtract(h),b=candidate.add(h);
     final left=signed(longitude(candidate)-longitude(a))*1440/minutes;
     final right=signed(longitude(b)-longitude(candidate))*1440/minutes;
     values.add('$minutes:$left/$right');
    }
    print('NODE_CANDIDATE mode=$mode utc=$candidate native=${speed(candidate)} slopes=${values.join(",")}');
   }
   // Independent centered longitude derivatives at several baselines.
   for(final minutes in [5,15,30,60,180]){
    double derivative(DateTime t)=>signed(longitude(t.add(Duration(minutes:minutes)))-longitude(t.subtract(Duration(minutes:minutes))))*720/minutes;
    var a=start;var x=derivative(a);var count=0;
    for(var b=start.add(const Duration(minutes:5));!b.isAfter(end);b=b.add(const Duration(minutes:5))){
     final y=derivative(b);
     if(x*y<0){count++;print('NODE_DENSE mode=$mode halfMinutes=$minutes from=$a to=$b');}
     a=b;x=y;
    }
    print('NODE_DENSE_TOTAL mode=$mode halfMinutes=$minutes crossings=$count');
    if(mode==LunarNodeMode.meanNode)expect(count,0);
   }
   var previous=start;
   var value=reference(previous);
   var crossings=0;
   for(var t=start.add(const Duration(hours:1));!t.isAfter(end);t=t.add(const Duration(hours:1))){
    final next=reference(t);
    if(value*next<0){
     crossings++;
     print('NODE_REFERENCE mode=$mode from=$previous to=$t left=$value right=$next');
     final lo=previous.subtract(const Duration(hours:1));
     final hi=t.add(const Duration(hours:1));
     expect(scan.unresolved.any((r)=>!r.$2.isBefore(lo)&&!r.$1.isAfter(hi)),isTrue,reason:'Missing reference reversal $mode $t');
    }
    previous=t;value=next;
   }
   print('NODE_STATIONS mode=$mode reference=$crossings candidates=${scan.stations.length} unresolved=${scan.unresolved.length} certified=${scan.certified}');
   if(mode==LunarNodeMode.trueNode)expect(crossings,greaterThan(0));
   if(mode==LunarNodeMode.meanNode){expect(crossings,0);expect(scan.stations,isEmpty);}
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
