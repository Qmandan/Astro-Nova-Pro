import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/stellar_analysis.dart';
void main(){
 test('equatorial horizon',(){final e=angularEvents(const Equatorial('x',0,0),0);expect(e.firstWhere((x)=>x.angle=='ASC').lst,270);expect(e.firstWhere((x)=>x.angle=='DSC').lst,90);});
 test('circumpolar',(){expect(angularEvents(const Equatorial('x',0,80),60).length,2);});
 test('wrap',(){expect(siderealMinutes(359,1),8);});
 test('declination',(){expect(declinationAspects(10,-10.5,1),{'Kontraparalel':0.5});});
}
