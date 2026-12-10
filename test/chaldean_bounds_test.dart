import 'package:flutter_test/flutter_test.dart';
import '../lib/chaldean_bounds.dart';
import '../lib/classical.dart';
void main(){
 for(final day in [true,false]){
  test('Chaldean full zodiac day=$day',(){
   final table=chaldeanBounds(day:day);
   final a=day?'Satürn':'Merkür',b=day?'Merkür':'Satürn';
   final rows=[
    ['Jüpiter','Venüs',a,b,'Mars'],
    ['Venüs',a,b,'Mars','Jüpiter'],
    [a,b,'Mars','Jüpiter','Venüs'],
    ['Mars','Jüpiter','Venüs',a,b],
   ];
   final totals=<String,int>{};
   for(var d=0;d<360;d++){
    final x=d%30;
    final i=x<8?0:x<15?1:x<21?2:x<26?3:4;
    final expected=rows[(d~/30)%4][i];
    for(final offset in [0.0,0.5,0.999]){
     expect(table.ruler(d+offset),expected);
     expect(boundRuler(d+offset,customBounds:table),expected);
    }
    totals[expected]=(totals[expected]??0)+1;
   }
   expect(totals,{'Satürn':day?78:66,'Merkür':day?66:78,'Jüpiter':72,'Venüs':75,'Mars':69});
  });
 }
}
