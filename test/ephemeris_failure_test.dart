import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final native=Platform.environment['ASTRO_NATIVE_TEST']=='1';
 test('Strict Swiss and JPL reject missing and corrupt files',(){
  final dir=Directory.systemTemp.createTempSync('astro-invalid-');
  try{
   final engine=Ephemeris();
   final epoch=DateTime.utc(2000,1,1,12);
   ChartData run(EphemerisMode mode,String path,{String jpl='de431.eph'}) =>
    EngineSettings(mode:mode,path:path,jplFile:jpl).calculate(engine,epoch,0,0,'W');
   expect(()=>run(EphemerisMode.swiss,'${dir.path}/missing'),throwsStateError);
   expect(()=>run(EphemerisMode.swiss,dir.path),throwsStateError);
   File('${dir.path}/sepl_18.se1').writeAsStringSync('invalid planetary data');
   File('${dir.path}/semo_18.se1').writeAsStringSync('invalid lunar data');
   expect(()=>run(EphemerisMode.swiss,dir.path),throwsStateError);
   expect(()=>run(EphemerisMode.jpl,dir.path),throwsStateError);
   File('${dir.path}/de431.eph').writeAsStringSync('invalid JPL data');
   expect(()=>run(EphemerisMode.jpl,dir.path),throwsStateError);
   File('${dir.path}/de440.bsp').writeAsStringSync('DAF/SPK');
   expect(()=>run(EphemerisMode.jpl,dir.path,jpl:'de440.bsp'),throwsStateError);
   expect(run(EphemerisMode.moshier,dir.path).planets.length,11);
  }finally{dir.deleteSync(recursive:true);}
 },skip:!native);
}
