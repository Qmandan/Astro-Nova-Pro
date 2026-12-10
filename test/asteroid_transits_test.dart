import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/asteroid_transits.dart';
import 'package:astro_nova_pro/ephemeris.dart';
void main(){test('return crossing across zero',(){final a=DateTime.utc(2026);final events=scanAsteroids(a,a.add(const Duration(hours:6)),(t)=>[Planet('asteroid:1',(359+t.difference(a).inSeconds/7200)%360,12)], [Planet('asteroid:1',0,0)],{'asteroid:1'});expect(events.length,1);expect(events.single.isReturn,true);expect(events.single.utc.difference(a).inSeconds,closeTo(7200,1));});}
