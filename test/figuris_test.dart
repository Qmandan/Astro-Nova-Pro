import 'package:flutter_test/flutter_test.dart';
import '../lib/figuris.dart';
import '../lib/almuten.dart';
void main(){test('last new moon across zero',(){final epoch=DateTime.utc(2026,1,1);final s=prenatalSyzygy(epoch.add(const Duration(days:3)),(t)=>[0.0,t.difference(epoch).inSeconds/86400*12]);expect(s.newMoon,true);expect(s.utc.difference(epoch).inSeconds.abs(),lessThanOrEqualTo(1));});test('day ruler from night hour',(){final a=DateTime.utc(2026,1,5,6);final h=planetaryHour(a.add(const Duration(hours:14)),a,a.add(const Duration(hours:12)),a.add(const Duration(days:1)),1);expect(planetaryDayRuler(h),'Ay');});}
