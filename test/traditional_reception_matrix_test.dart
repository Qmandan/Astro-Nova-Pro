import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/ephemeris.dart';
import '../lib/analysis.dart';
void main(){
 test('AUDIT-08G antiscia reflection and involution',(){
  for(var i=0;i<3600;i++){
   final x=i/10;
   expect(antiscia(antiscia(x)),closeTo(x,1e-9));
   expect(contraAntiscia(contraAntiscia(x)),closeTo(x,1e-9));
   expect(separation(antiscia(x),contraAntiscia(x)),closeTo(180,1e-9));
   expect(norm(x+antiscia(x)),closeTo(180,1e-9));
  }
 });
 test('AUDIT-08G reception score and mutual relation matrix',(){
  const owners=['Mars','Venüs','Merkür','Ay','Güneş','Merkür','Venüs','Mars','Jüpiter','Satürn','Satürn','Jüpiter'];
  var count=0;
  for(var a=0;a<12;a++){
   for(var b=0;b<12;b++){
    final p=List.generate(7,(i)=>Planet(classicalNames[i],((a+i*b)%12)*30.0+15,1));
    for(final day in [true,false]){
     for(final profile in BoundProfile.values){
      final rows=receptionCandidates(p,day:day,boundProfile:profile);
      for(final guest in p){
       for(final host in p.where((x)=>x.name!=guest.name)){
        final expected=essentialScores(guest.longitude,day:day,boundProfile:profile)[host.name]!;
        final matches=rows.where((r)=>r.guest==guest.name&&r.host==host.name);
        expect(matches.length,expected==0?0:1);
        if(expected>0){
         final r=matches.single;
         expect(receptionScore(r),expected);
         expect(r.dignities.contains(ReceptionDignity.domicile),owners[guest.longitude~/30]==host.name);
         expect(isMutualReception(r,rows),essentialScores(host.longitude,day:day,boundProfile:profile)[guest.name]!>0);
        }
       }
      }
      count++;
     }
    }
   }
  }
  expect(count,1152);
 });
}
