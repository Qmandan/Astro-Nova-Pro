import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/combined_dignity.dart';
import '../lib/ephemeris.dart';
void main(){
 test('All signs and sects in both triplicity profiles',(){
 const days=['Güneş','Venüs','Satürn','Venüs'];
 const nights=['Jüpiter','Ay','Merkür','Mars'];
 for(var i=0;i<12;i++){
 final l=i*30.0+15;
 expect(triplicityRuler(l,day:true),days[i%4]);
 expect(triplicityRuler(l,day:false),nights[i%4]);
 expect(triplicityRuler(l,day:true,profile:TriplicityProfile.lilly),i%4==3?'Mars':days[i%4]);
 expect(triplicityRuler(l,day:false,profile:TriplicityProfile.lilly),nights[i%4]);
 }
 });
 test('Lilly water triplicity affects essential and reception evidence',(){
 final mars=Planet('Mars',95,0.5);
 final venus=Planet('Venüs',100,1);
 expect(essentialDignityItems(mars,day:true,profile:TriplicityProfile.lilly).map((x)=>x.key),contains('triplicity'));
 expect(essentialDignityItems(mars,day:true).map((x)=>x.key),isNot(contains('triplicity')));
 final rows=receptionCandidates([mars,venus],day:true,profile:TriplicityProfile.lilly);
 expect(rows.any((r)=>r.guest=='Venüs'&&r.host=='Mars'&&r.dignities.contains(ReceptionDignity.triplicity)),isTrue);
 });
}
