import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/relationship.dart';
void main(){test('Zodyak sınırı',(){expect(midpoint(350,10),closeTo(0,1e-9));expect(midpoint(10,350),closeTo(0,1e-9));expect(()=>midpoint(0,180),throwsStateError);});test('Davison zaman',(){expect(davisonTime(DateTime.utc(2000,1,1),DateTime.utc(2000,1,3)),DateTime.utc(2000,1,2));});test('Tarih çizgisi',(){final p=geographicMidpoint(0,170,0,-170);expect(p[0],closeTo(0,1e-9));expect(p[1].abs(),closeTo(180,1e-9));});}
