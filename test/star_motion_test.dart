import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/star_motion.dart';
void main(){test('RA wrap and frame comparison',(){expect(signedDelta(359,1),2);final m=MotionComparison(const StarMotion(359,10,0,11),const StarMotion(1,11,4,13));expect(m.fixedRaChange,2);expect(m.fixedDecChange,1);expect(m.frameRaChange,2);expect(m.frameDecChange,1);});}
