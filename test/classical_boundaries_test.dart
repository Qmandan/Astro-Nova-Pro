import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';

void main(){
 for(final usePtolemy in [false,true]){
  test('All 60 bound intervals and endpoints: Ptolemy=$usePtolemy',(){
   final table=usePtolemy?ptolemy:egyptian;
   expect(table.length,12);
   for(var sign=0;sign<12;sign++){
    final entries=table[sign].split(' ');
    expect(entries.length,5);
    var start=0;
    final owners=<int>{};
    for(final entry in entries){
     final fields=entry.split(':');
     final owner=int.parse(fields[0]);
     final end=int.parse(fields[1]);
     expect(owner,inInclusiveRange(2,6));
     expect(owners.add(owner),isTrue);
     expect(end,greaterThan(start));
     expect(boundRuler(sign*30.0+start,usePtolemy:usePtolemy),classicalNames[owner]);
     expect(boundRuler(sign*30.0+end-0.00001,usePtolemy:usePtolemy),classicalNames[owner]);
     start=end;
    }
    expect(start,30);
   }
   expect(boundRuler(360,usePtolemy:usePtolemy),boundRuler(0,usePtolemy:usePtolemy));
  });
 }
 test('All 36 Chaldean faces and exact boundaries',(){
  const expected=[
   'Mars Güneş Venüs','Merkür Ay Satürn','Jüpiter Mars Güneş',
   'Venüs Merkür Ay','Satürn Jüpiter Mars','Güneş Venüs Merkür',
   'Ay Satürn Jüpiter','Mars Güneş Venüs','Merkür Ay Satürn',
   'Jüpiter Mars Güneş','Venüs Merkür Ay','Satürn Jüpiter Mars'];
  for(var sign=0;sign<12;sign++){
   final names=expected[sign].split(' ');
   for(var face=0;face<3;face++){
    final start=sign*30.0+face*10;
    expect(faceRuler(start),names[face]);
    expect(faceRuler(start+9.99999),names[face]);
   }
  }
  expect(faceRuler(360),'Mars');
  expect(faceRuler(-0.00001),'Mars');
 });
}
