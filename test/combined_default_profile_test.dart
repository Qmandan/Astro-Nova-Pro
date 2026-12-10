import 'package:flutter_test/flutter_test.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';
void main(){
 test('Combined essential dignity defaults to Egyptian bounds',(){
 final p=Planet('Merkür',13,1);
 expect(essentialDignityItems(p,day:true).map((x)=>x.key),contains('bound'));
 expect(essentialDignityItems(p,day:true,usePtolemy:true).map((x)=>x.key),isNot(contains('bound')));
 });
}
