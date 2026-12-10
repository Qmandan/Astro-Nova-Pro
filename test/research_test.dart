import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/research.dart';
import 'package:astro_nova_pro/catalog.dart';
import 'package:astro_nova_pro/star_events.dart';
void main(){test('wrap',(){expect(longitudeChange(359,1),2);});test('catalog',(){expect(parseAsteroidNames('# comment\n433 Eros\n').single.number,433);});test('UTC tolerance',(){final t=DateTime.utc(2026);expect(compareEvents([StarEvent('A',t,null)],[StarEvent('B',t.add(const Duration(minutes:3)),null)],4).length,1);});}
