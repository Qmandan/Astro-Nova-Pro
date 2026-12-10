import 'package:flutter_test/flutter_test.dart';
import '../lib/primary_directions.dart';
void main(){test('semi arc at equator',(){expect(semiArc(30,0),closeTo(90,1e-10));expect(semiArc(80,70),isNull);});test('quadrant boundaries and sign',(){expect(proportionalHourAngle(60,60,100),100);expect(proportionalHourAngle(-60,60,100),-100);expect(proportionalHourAngle(120,60,100),140);expect(proportionalHourAngle(0,60,100),0);});}
