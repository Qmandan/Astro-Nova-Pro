import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental.dart';
import '../lib/ephemeris.dart';

// Christian Astrology (1647), chapter XXVIII, p. 178.
// https://zodiac.stream/library/lilly/30-if-the-querent-shall-be-rich-or-poore/
// Isolated historical testimonies, not a reconstruction of the entire chart.
// Saturn 15 Sagittarius 19, third house, retrograde 2 arcmin/day,
// occidental and free from combustion. Essential peregrine penalty excluded.
void main(){
 test('Lilly Saturn accidental subtotal: six strengths, nine weaknesses',(){
  final saturn=Planet('Satürn',240+15+19/60,-2/60);
  // Synthetic cusps and Sun reproduce only the documented conditions.
  final cusps=List.generate(12,(i)=>(190+i*30.0)%360);
  final chart=ChartData([Planet('Güneş',200,57/60),saturn],cusps,190,100);
  final result=summarizeAccidental(saturn,chart);
  expect({for(final item in result.items)item.key:item.score},
    {'house':1,'retro':-5,'slow':-2,'free':5,'occidental':-2});
  expect(result.positive,6);
  expect(result.negative,-9);
  expect(result.net,-3);
  expect(result.starsComplete,isFalse);
 });
}
