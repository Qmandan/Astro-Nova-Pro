import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/almuten.dart';

void main(){
 test('AUDIT-08B/D full dignity matrix and Almuten aggregation',(){
  const domicile=['Mars','Venüs','Merkür','Ay','Güneş','Merkür','Venüs','Mars','Jüpiter','Satürn','Satürn','Jüpiter'];
  const exalt={0:'Güneş',1:'Ay',3:'Jüpiter',5:'Merkür',6:'Satürn',9:'Mars',11:'Venüs'};
  const dayRulers=['Güneş','Venüs','Satürn','Venüs'];
  const nightRulers=['Jüpiter','Ay','Merkür','Mars'];
  const faces=['Mars','Güneş','Venüs','Merkür','Ay','Satürn','Jüpiter'];
  var count=0;
  for(final bounds in BoundProfile.values){
   final table=switch(bounds){
    BoundProfile.egyptian=>egyptian,
    BoundProfile.legacyPtolemy=>ptolemy,
    BoundProfile.lilly1647=>lillyBounds,
    BoundProfile.solarFirePtolemaic=>solarFireBounds,
   };
   for(final trip in TriplicityProfile.values){
    for(final day in [true,false]){
     final totals={for(final n in classicalNames)n:0};
     final points=<double>[];
     for(var degree=0;degree<360;degree++){
      for(final fraction in [0.0,0.5,0.99999]){
       final lon=degree+fraction;
       final sign=degree~/30;
       final expected={for(final n in classicalNames)n:0};
       void add(String? name,int score){if(name!=null)expected[name]=expected[name]!+score;}
       add(domicile[sign],5);
       add(exalt[sign],4);
       add(trip==TriplicityProfile.lilly&&sign%4==3?'Mars':(day?dayRulers:nightRulers)[sign%4],3);
       final entry=table[sign].split(' ').map((s)=>s.split(':')).firstWhere((e)=>lon-sign*30<int.parse(e[1]));
       add(classicalNames[int.parse(entry[0])],2);
       add(faces[degree~/10%7],1);
       final actual=essentialScores(lon,day:day,boundProfile:bounds,profile:trip);
       expect(actual,expected,reason:'$bounds $trip day=$day longitude=$lon');
       expect(actual.values.fold<int>(0,(a,b)=>a+b),exalt.containsKey(sign)?15:11);
       for(final e in expected.entries){totals[e.key]=totals[e.key]!+e.value;}
       points.add(lon);
       count++;
      }
     }
     expect(almutenScores(points,day:day,boundProfile:bounds,profile:trip),totals);
    }
   }
  }
  expect(count,17280);
  print('AUDIT-08B/D dignity cases=$count');
 });
}
