import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import '../lib/primary_directions.dart';
import '../lib/ephemeris.dart';

double rad(double x)=>x*math.pi/180;
double diff(double a,double b)=>(norm(a-b+180)-180).abs();

void main(){
 test('AUDIT-09 equatorial and horizon geometry matrix',(){
  var count=0;
  for(final eps in [22.0,23.44,24.0]){
   for(var lon=0;lon<360;lon+=5){
    for(final beta in [-20.0,-5.0,0.0,5.0,20.0]){
     final p=equatorialPoint(lon.toDouble(),beta,eps);
     final ra=rad(p.ra),d=rad(p.dec),e=rad(eps);
     final x=math.cos(d)*math.cos(ra);
     final y=math.cos(d)*math.sin(ra)*math.cos(e)+math.sin(d)*math.sin(e);
     final z=-math.cos(d)*math.sin(ra)*math.sin(e)+math.sin(d)*math.cos(e);
     expect(diff(math.atan2(y,x)*180/math.pi,lon.toDouble()),lessThan(1e-8));
     expect(math.asin(z)*180/math.pi,closeTo(beta,1e-8));
     if(beta==0)expect(diff(p.ra,rightAscension(lon.toDouble(),eps)),lessThan(1e-8));
     for(final lat in [-70.0,-45.0,0.0,45.0,70.0]){
      for(final rising in [true,false]){
       final sid=horizonSidereal(p,lat,rising);
       if(sid==null){
        expect((math.tan(rad(lat))*math.tan(d)).abs(),greaterThanOrEqualTo(1));
       }else{
        final h=rad(sid-p.ra);
        expect(math.sin(rad(lat))*math.sin(d)+math.cos(rad(lat))*math.cos(d)*math.cos(h),closeTo(0,1e-9));
        expect(-math.cos(rad(lat))*math.cos(d)*math.sin(h),rising?greaterThan(0):lessThan(0));
       }
       count++;
      }
     }
    }
   }
  }
  expect(count,10800);
 });
 test('AUDIT-09 meridian and angular conjunction consistency',(){
  for(var mc=0;mc<360;mc+=15){
   final c=ChartData(List.generate(12,(i)=>Planet('P$i',i*30.0+7,1)),[],0,mc.toDouble());
   for(final key in DirectionKey.values){
    final a=meridianDirections(c,23.44,key,maxYears:400);
    final b=angularDirections(c,23.44,38,key,maxYears:400,aspects:[0]).hits;
    expect(a.length,48);
    for(final h in a){
     final match=b.singleWhere((x)=>x.body==h.body&&x.angle=='${h.angle} (0°)'&&x.converse==h.converse);
     expect(diff(h.arc,match.arc),lessThan(1e-8));
     expect(h.years,closeTo(match.years,1e-8));
     expect(h.years*directionRate(key),closeTo(h.arc,1e-8));
    }
    expect(a.map((x)=>x.years),orderedEquals(a.map((x)=>x.years).toList()..sort()));
   }
  }
 });
 test('AUDIT-09 semi-arc phase inverse matrix',(){
  for(var semi=5;semi<180;semi+=5){
   for(var hour=-180;hour<180;hour+=3){
    final phase=mundanePhase(hour.toDouble(),semi.toDouble());
    expect(diff(mundaneHour(phase,semi.toDouble()),hour.toDouble()),lessThan(1e-8));
   }
  }
 });
}
