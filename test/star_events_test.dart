import 'package:flutter_test/flutter_test.dart';
import '../lib/star_events.dart';
void main(){test('Julian UTC epoch',(){expect(fromJulian(2440587.5),DateTime.utc(1970));expect(fromJulian(2451545.0),DateTime.utc(2000,1,1,12));});}
