import 'package:flutter_test/flutter_test.dart';
import '../lib/accidental.dart';
import '../lib/ephemeris.dart';
void main(){test('solar boundaries',(){expect(solarCondition(17/60),'cazimi');expect(solarCondition(0.3),'combust');expect(solarCondition(8.5),'beams');expect(solarCondition(17),'free');});test('retrograde and wrap',(){final p=Planet('Mars',359,-0.2);final c=ChartData([Planet('Güneş',1,1),p],List.generate(12,(i)=>i*30.0),0,270);final a=accidental(p,c);expect(a.any((x)=>x.key=='retro'),true);expect(a.any((x)=>x.key=='combust'),true);});}
