import 'package:flutter_test/flutter_test.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';
void main(){
 test('Detriment and peregrine coexist',(){
 final rows=essentialDignityItems(Planet('Mars',35,0.5),day:true);
 expect(rows.map((x)=>x.key),containsAll(['detriment','peregrine']));
 });
 test('Own face prevents peregrine even in detriment',(){
 final rows=essentialDignityItems(Planet('Venüs',25,0.5),day:true);
 expect(rows.map((x)=>x.key),containsAll(['detriment','face']));
 expect(rows.map((x)=>x.key),isNot(contains('peregrine')));
 });
 test('Combined net and incomplete metadata',(){
 final p=Planet('Mars',35,0.5);
 final chart=ChartData([Planet('Güneş',100,1),p],List.generate(12,(i)=>i*30.0),0,270);
 final result=combinedDignity(p,chart,day:true);
 expect(result.essentialNet,-10);
 expect(result.net,result.essentialNet+result.accidental.net);
 expect(result.starsComplete,isFalse);
 });

 test('Mutual domicile reception evidence is grouped by partner',(){
 final p=Planet('Venüs',5,1);
 final q=Planet('Mars',185,0.5);
 final rows=mutualReceptionEvidence(p,[p,q],day:true);
 expect(rows.length,1);
 expect(rows.single.outgoing.host,'Mars');
 expect(rows.single.incoming.host,'Venüs');
 expect(mutualReceptionEvidence(p,[p],day:true),isEmpty);
 });
}
