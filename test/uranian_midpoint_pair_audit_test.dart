import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/midpoints.dart';

void main(){
 test('pair axes agree with independent modular sum residual',(){
  final random=Random(281);
  for(final n in [4,8,16]){
   final points=List.generate(n,(i)=>Planet('P$i',random.nextDouble()*360,0));
   final pairs=midpoints(points);
   for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
    for(final orb in [0.0,0.5,1.0,3.0]){
     final expected=<String,double>{};
     final period=min(360.0,2*dial);
     for(var i=0;i<pairs.length;i++){
      for(var j=i+1;j<pairs.length;j++){
       final a=pairs[i],b=pairs[j];
       final raw=(a.a.longitude+a.b.longitude-b.a.longitude-b.b.longitude).abs()%period;
       final residual=min(raw,period-raw)/2;
       if(residual<=orb)expected['$i/$j']=residual;
      }
     }
     final hits=midpointPairHits(pairs,dial:dial,orb:orb).toList();
     expect(hits.length,expected.length);
     for(final h in hits){
      final key='${pairs.indexOf(h.first)}/${pairs.indexOf(h.second)}';
      expect(expected.remove(key),closeTo(h.orb,1e-9));
     }
     expect(expected,isEmpty);
    }
   }
  }
 });
 test('opposite axes, inclusive boundaries and duplicate pair rejection',(){
  final a=Planet('A',350,0),b=Planet('B',10,0);
  final c=Planet('C',170,0),d=Planet('D',190,0);
  final first=midpoints([a,b]).single,second=midpoints([c,d]).single;
  for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
   expect(midpointPairHits([first,second],dial:dial,orb:0).single.orb,0);
   expect(midpointPairHits([first,Midpoint(b,a,180)],dial:dial,orb:0),isEmpty);
   final shifted=midpoints([Planet('E',171,0),Planet('F',191,0)]).single;
   expect(midpointPairHits([first,shifted],dial:dial,orb:1).single.orb,1);
   expect(midpointPairHits([first,shifted],dial:dial,orb:0.99),isEmpty);
  }
 });
 test('invalid input fails explicitly',(){
  expect(()=>midpointPairHits([],dial:30).toList(),throwsArgumentError);
  expect(()=>midpointPairHits([],orb:double.nan).toList(),throwsArgumentError);
 });
}
