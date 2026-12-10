import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
// F. E. Robbins, Tetrabiblos, Book I, Egyptian terms, p. 97.
// https://penelope.uchicago.edu/Thayer/E/Roman/Texts/Ptolemy/Tetrabiblos/1b%2A.html
void main(){
 test('Egyptian bounds match independent historical widths',(){
 const names={'J':'Jüpiter','V':'Venüs','M':'Merkür','A':'Mars','S':'Satürn'};
 const rows=['J6 V6 M8 A5 S5','V8 M6 J8 S5 A3','M6 J6 V5 A7 S6','A7 V6 M6 J7 S4','J6 V5 S7 M6 A6','M7 V10 J4 A7 S2','S6 M8 J7 V7 A2','A7 V4 M8 J5 S6','J12 V5 M4 S5 A4','M7 J7 V8 S4 A4','M7 V6 J7 A5 S5','V12 J4 M3 A9 S2'];
 final totals=<String,int>{};
 for(var sign=0;sign<12;sign++){
 var offset=0;
 for(final cell in rows[sign].split(' ')){
 final name=names[cell[0]]!;
 final width=int.parse(cell.substring(1));
 for(var d=0;d<width;d++){
 expect(boundRuler(sign*30.0+offset+d),name);
 expect(boundRuler(sign*30.0+offset+d+0.99999),name);
 }
 totals.update(name,(v)=>v+width,ifAbsent:()=>width);
 offset+=width;
 }
 expect(offset,30);
 }
 expect(totals,{'Satürn':57,'Jüpiter':79,'Mars':66,'Venüs':82,'Merkür':76});
 });
}
