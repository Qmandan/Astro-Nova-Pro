import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/predictive.dart';
import '../lib/uranian_factor.dart';
import '../lib/uranian_formula.dart';
import '../lib/uranian_native_contacts.dart';

void main(){
 test('Native mixed layer equations and orb boundaries',(){
  final engine=Predictive(Ephemeris(),38.42,27.14,'P');
  final birth=DateTime.utc(2000,4,10);
  final a=DateTime.utc(2024,4,1),b=DateTime.utc(2024,5,1);
  String id(UranianLayer l)=>UranianFactorId(l,UranianFactorKind.planet,'Güneş').key;
  double sun(ChartData c)=>c.planets.singleWhere((p)=>p.name=='Güneş').longitude;
  for(final layer in [UranianLayer.natal,UranianLayer.progressed,UranianLayer.solarArc]){
   double residual(DateTime t)=>signed(sun(engine.at(t))-sun(switch(layer){
    UranianLayer.natal=>engine.at(birth),
    UranianLayer.progressed=>engine.progressed(birth,t),
    UranianLayer.solarArc=>engine.solarArc(birth,t),
    _=>throw StateError('Unexpected layer')
   }));
   for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
    final expected=<DateTime>[];
    for(var left=a;left.isBefore(b);){
     final next=left.add(const Duration(hours:6));
     final right=next.isAfter(b)?b:next;
     final x=residual(left),y=residual(right);
     for(final offset in [-0.5,0.0,0.5]){
      for(var k=((x-offset)/dial).ceil();k<=((y-offset)/dial).floor();k++){
       final level=k*dial+offset;
       var lo=left,hi=right;
       while(hi.difference(lo).inMicroseconds>100000){
        final m=lo.add(Duration(microseconds:hi.difference(lo).inMicroseconds~/2));
        if(residual(m)<level){lo=m;}else{hi=m;}
       }
       expected.add(hi);
      }
     }
     left=right;
    }
    expected.sort();
    final r=scanNativeUranianFormula(engine,birth,a,b,'',UranianFormula('Mixed Sun',[FormulaTerm(id(UranianLayer.transit),1)],dial:dial,orb:0.5),id(layer),speedBound:2,accelerationBound:1);
    // A finite interval may contain no contact at a wider dial.
    // Exact count equality also checks that no false contacts are emitted.
    expect(r.contacts.length,expected.length);
    for(var i=0;i<expected.length;i++){
     expect(r.contacts[i].utc.difference(expected[i]).inMicroseconds.abs(),lessThanOrEqualTo(1000000));
    }
    print('MIXED_CONTACT layer=${layer.name} dial=$dial count=${expected.length}');
   }
  }
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1',timeout:const Timeout(Duration(minutes:5)));
}
