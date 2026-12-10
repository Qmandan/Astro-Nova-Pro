import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/ephemeris_store.dart';
void main(){test('strict engine flags',(){expect(engineMatches(258,EphemerisMode.swiss),true);expect(engineMatches(260,EphemerisMode.swiss),false);expect(engineMatches(-1,EphemerisMode.jpl),false);expect(engineMatches(257,EphemerisMode.jpl),true);});test('JPL import names',(){expect(ephemerisRelativePath('de431.eph'),'de431.eph');expect(ephemerisRelativePath('../de431.eph'),isNull);});}
