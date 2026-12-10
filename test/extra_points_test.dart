import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/ephemeris.dart';
import 'package:astro_nova_pro/extra_points.dart';
void main(){test('Lots reverse at night and south node wraps',(){final c=ChartData([Planet('Güneş',350,1),Planet('Ay',20,13),Planet('Kuzey Ay Düğümü',250,-0.05)],List.generate(12,(i)=>i*30.0),10,280);expect(arabicLots(c,day:true)['Şans Noktası'],40);expect(arabicLots(c,day:false)['Şans Noktası'],340);expect(arabicLots(c,day:true)['Güney Ay Düğümü'],70);});}
