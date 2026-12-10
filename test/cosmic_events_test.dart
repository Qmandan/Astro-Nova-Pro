import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/cosmic_events.dart';
import 'package:astro_nova_pro/star_events.dart';
void main(){test('same horizon event across midnight, signed offset',(){final t=DateTime.utc(2025,1,1);final a=StarEvent('Doğuş',t,null);final b=StarEvent('Doğuş',t.subtract(const Duration(minutes:3)),null);final c=StarEvent('Batış',t,null);expect(matchCosmic([a],[b,c],4).single.offsetMinutes,3);expect(matchCosmic([a],[b],2),isEmpty);});}
