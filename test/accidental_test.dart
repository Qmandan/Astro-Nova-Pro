import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental.dart';
import '../lib/ephemeris.dart';
void main(){test('solar boundaries',(){expect(solarCondition(17/60),'cazimi');expect(solarCondition(0.3),'combust');expect(solarCondition(8.5),'beams');expect(solarCondition(17),'free');});test('retrograde and wrap',(){final p=Planet('Mars',359,-0.2);final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(i)=>i*30.0),0,270);final a=accidental(p,c);expect(a.any((x)=>x.key=='retro'),true);expect(a.any((x)=>x.key=='beams'),true);});test('Lilly house scores across all twelve houses',(){
 final expected=[5,3,1,4,3,-2,4,-2,2,5,4,-5];
 for(var i=0;i<12;i++){
 final p=Planet('Mars',i*30.0+10,0.6);
 final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(j)=>j*30.0),0,270);
 expect(accidental(p,c).first.score,expected[i],reason:'house ${i+1}');
 }
});test('Same sign combustion',(){
 final p=Planet('Mars',5,0.6);
 final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(i)=>i*30.0),0,270);
 expect(accidental(p,c).any((x)=>x.key=='combust'),isTrue);
});}
