import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
import '../lib/advanced_reception.dart';

void main(){
 test('Mixed major reception is reciprocal and unique',(){
 final a=Reception('Mars','Venüs',[ReceptionDignity.domicile]);
 final b=Reception('Venüs','Mars',[ReceptionDignity.exaltation]);
 final p=mutualReceptionPairs([a,b,a]).single;
 expect(p.hasMixed,true);
 expect(p.hasSame,false);
 expect(p.hasMajorBoth,true);
 expect(mutualReceptionPairs([a]),isEmpty);
 });
 test('Same and mixed evidence can coexist',(){
 final p=mutualReceptionPairs([
 Reception('Mars','Venüs',[ReceptionDignity.domicile,ReceptionDignity.face]),
 Reception('Venüs','Mars',[ReceptionDignity.domicile])
 ]).single;
 expect(p.shared,{ReceptionDignity.domicile});
 expect(p.hasMixed,true);
 expect(p.hasSame,true);
 expect(()=>p.forward.dignities.clear(),throwsUnsupportedError);
 });
}
