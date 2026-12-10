import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/primary_directions.dart';
void main(){
 test('angular anchors',(){for(final s in [40.0,90.0,140.0]){expect(mundanePhase(s,s),closeTo(90,1e-9));expect(mundanePhase(-s,s),closeTo(270,1e-9));expect(mundanePhase(180,s),closeTo(180,1e-9));}});
 test('phase inverse',(){for(final s in [40.0,90.0,140.0]){for(final p in [0.0,60.0,90.0,120.0,180.0,240.0,270.0,300.0]){expect(mundanePhase(mundaneHour(p,s),s),closeTo(p,1e-9));}}});
}
