import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/almuten.dart';
void main(){test('fortune sect',(){expect(fortune(10,20,40,true),30);expect(fortune(10,20,40,false),350);});test('ties',(){expect(winners({'A':5,'B':5,'C':2}),'A (5) / B (5)');});test('planetary hours boundaries',(){final r=DateTime.utc(2026,12,7,6),s=r.add(const Duration(hours:10)),n=r.add(const Duration(days:1));expect(planetaryHour(r,r,s,n,1).ruler,'Ay');expect(planetaryHour(s,r,s,n,1).index,13);expect(planetaryHour(n.subtract(const Duration(seconds:1)),r,s,n,1).index,24);});}
