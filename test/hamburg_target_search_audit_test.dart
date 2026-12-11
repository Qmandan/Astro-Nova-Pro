import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/hamburg.dart';
import '../lib/midpoints.dart';

void main(){
 test('target search matches exhaustive reference',(){
  final rng=Random(26010);
  for(final n in [4,8,15,25]){
   final points=List.generate(n,(i)=>Planet('P$i',rng.nextDouble()*360,0));
   final all=planetPictures(points);
   for(final target in points.take(4)){
    for(final dial in [11.25,22.5,45.0,90.0,180.0,360.0]){
     for(final orb in [0.0,0.5,1.0,2.0,3.0]){
      String key(PlanetPicture p)=>'${p.a.name}/${p.b.name}/${p.c.name}';
      final expected=all.where((p)=>!identical(p.a,target)&&!identical(p.b,target)&&!identical(p.c,target)&&dialDistance(target.longitude,p.longitude,dial)<=orb).map(key).toSet();
      final actual=matchingPlanetPictures(points,target,dial,orb);
      expect(actual.length,expected.length);
      expect(actual.map(key).toSet(),expected);
      for(var i=1;i<actual.length;i++){
       expect(dialDistance(target.longitude,actual[i-1].longitude,dial),lessThanOrEqualTo(dialDistance(target.longitude,actual[i].longitude,dial)));
      }
     }
    }
   }
  }
 });
 test('large catalog exact matches and inclusive boundary',(){
  final target=Planet('Target',0,0);
  final points=[target,...List.generate(108,(i)=>Planet('P$i',i.toDouble(),0))];
  final hits=matchingPlanetPictures(points,target,360,0);
  var expected=0;
  for(var i=0;i<108;i++){
   for(var j=i+1;j<108;j++){
    if(i+j<108&&i+j!=i&&i+j!=j)expected++;
   }
  }
  expect(hits.length,expected);
  expect(hits.every((p)=>p.longitude==0),isTrue);
  final a=Planet('A',10,0),b=Planet('B',20,0),c=Planet('C',29,0);
  expect(matchingPlanetPictures([target,a,b,c],target,360,1).length,1);
  expect(matchingPlanetPictures([target,a,b,c],target,360,0.99),isEmpty);
 });
 test('invalid inputs are rejected',(){
  final p=Planet('P',0,0);
  for(final orb in [-1.0,double.nan,double.infinity,12.0]){
   expect(()=>matchingPlanetPictures([p],p,22.5,orb),throwsArgumentError);
  }
  expect(()=>matchingPlanetPictures([p],p,30,1),throwsArgumentError);
  expect(()=>matchingPlanetPictures([Planet('bad',double.nan,0)],p,90,1),throwsArgumentError);
 });
}
