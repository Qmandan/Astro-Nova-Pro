import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/dynamic_direction_key.dart';
void main(){
 test('wrap and interpolation',(){final k=SolarDirectionKey([359,0,1.2]);expect(k.age(1.6),closeTo(1.5,1e-10));expect(k.age(0),0);expect(k.age(3),isNull);});
 test('reject backward motion',(){expect(()=>SolarDirectionKey([2,1]),throwsArgumentError);});
}
