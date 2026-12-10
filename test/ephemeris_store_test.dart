import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris_store.dart';
void main(){test('Swiss file routing',(){expect(ephemerisRelativePath('se00433.se1'),'ast0/se00433.se1');expect(ephemerisRelativePath('s136199.se1'),'ast136/s136199.se1');expect(ephemerisRelativePath('sepl_18.se1'),'sepl_18.se1');expect(ephemerisRelativePath('sefstars.txt'),'sefstars.txt');expect(ephemerisRelativePath('../sefstars.txt'),isNull);expect(ephemerisRelativePath('bad.exe'),isNull);});}
