import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog.dart';
void main(){test('Swiss asteroid IDs',(){expect(swissId(1),17);expect(swissId(2060),15);expect(swissId(433),10433);expect(()=>asteroid(0),throwsArgumentError);});test('Star aliases deduplicate by designation',(){final s=parseStars('A,alX,ICRS,1,2,3,4,5,6,7,8,9,10,11\nB,alX,ICRS,1,2,3,4,5,6,7,8,9,10,11');expect(s.length,1);expect(s.first.query,',alX');});}
