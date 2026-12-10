import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/graph_ephemeris.dart';
import 'package:astro_nova_pro/dynamic_report.dart';
void main(){test('direct seam',(){final s=dialSegments(89,91,90);expect(s.length,2);expect(s.first,[0,89,0.5,90]);expect(s.last,[0.5,0,1,1]);});test('retro seam',(){final s=dialSegments(1,359,90);expect(s.length,2);expect(s.last,[0.5,90,1,89]);});test('observed interval',(){final a=DateTime.utc(2027),b=a.add(const Duration(days:2));final s=timeSpans([DynamicEvent(a.add(const Duration(days:1)),'Mars: orb çıkışı')],a,b);expect(s.single.clippedStart,true);expect(s.single.end,a.add(const Duration(days:1)));});}
