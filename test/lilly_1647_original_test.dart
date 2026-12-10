import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';

void main(){
 // Christian Astrology (1647), printed p.104, Wellcome scan.
 // Taurus Saturn endpoint appears corrected to 26 in the scan.
 const rows=[
 'Jüpiter:6 Venüs:14 Merkür:21 Mars:26 Satürn:30',
 'Venüs:8 Merkür:15 Jüpiter:22 Satürn:26 Mars:30',
 'Merkür:7 Jüpiter:14 Venüs:21 Satürn:25 Mars:30',
 'Mars:6 Jüpiter:13 Merkür:20 Venüs:27 Satürn:30',
 'Satürn:6 Merkür:13 Venüs:19 Jüpiter:25 Mars:30',
 'Merkür:7 Venüs:13 Jüpiter:18 Satürn:24 Mars:30',
 'Satürn:6 Venüs:11 Jüpiter:19 Merkür:24 Mars:30',
 'Mars:6 Jüpiter:14 Venüs:21 Merkür:27 Satürn:30',
 'Jüpiter:8 Venüs:14 Merkür:19 Satürn:25 Mars:30',
 'Venüs:6 Merkür:12 Jüpiter:19 Mars:25 Satürn:30',
 'Satürn:6 Merkür:12 Venüs:20 Jüpiter:25 Mars:30',
 'Venüs:8 Jüpiter:14 Merkür:20 Mars:26 Satürn:30',
 ];
 test('Original Lilly table at 1080 zodiac positions',(){
  for(var sign=0;sign<12;sign++){
   final terms=rows[sign].split(' ').map((s)=>s.split(':')).toList();
   for(var d=0;d<30;d++){
    final expected=terms.firstWhere((t)=>d<int.parse(t[1]))[0];
    for(final offset in [0.0,0.5,0.999]){
     expect(boundRuler(sign*30+d+offset,boundProfile:BoundProfile.lilly1647),expected,reason:'sign=$sign degree=$d offset=$offset');
    }
   }
  }
 });
}
