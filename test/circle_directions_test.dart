import 'package:flutter_test/flutter_test.dart';
import '../lib/primary_directions.dart';
void main(){
 for(final m in [MundaneMethod.regiomontanus,MundaneMethod.campanus]){
 test('$m projection inverse',(){for(final h in [0.0,45.0,90.0,180.0,270.0]){final p=circlePhase(h,12,38,m)!;expect(circleHours(p,12,38,m).any((x)=>(norm(x-h+180)-180).abs()<1e-6),isTrue);}});
 }
}
