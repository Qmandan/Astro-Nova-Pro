import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris_audit.dart';
void main(){test('period and asteroid filenames',(){expect(ephemerisPeriod(2025),'18');expect(ephemerisPeriod(2400),'24');expect(ephemerisPeriod(-1),'m06');expect(asteroidFileCandidates(1,2025),['seas_18.se1']);expect(asteroidFileCandidates(136199,2025).first,'ast136/s136199.se1');expect(asteroidFileCandidates(433,2025).last,'ast0/se00433s.se1');});}
