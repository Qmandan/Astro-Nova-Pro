import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 test('JPL preflight rejects missing, truncated and renamed SPICE files',() async {
  final dir=await Directory.systemTemp.createTemp('jpl-format');
  try{
   expect(()=>validateJplFile(dir.path,'de440.bsp'),throwsStateError);
   expect(()=>validateJplFile(dir.path,'de440.eph'),throwsStateError);
   final file=File('${dir.path}/de440.eph');
   for(final content in ['','abc','DAF/SPK simulated header','NAIF/DAF simulated header']){
    await file.writeAsString(content);
    expect(()=>validateJplFile(dir.path,'de440.eph'),throwsStateError,reason:content);
   }
   await file.writeAsString('Unknown header');
   // Passing preflight is not proof of a valid JPL ephemeris.
   expect(()=>validateJplFile(dir.path,'de440.eph'),returnsNormally);
  }finally{await dir.delete(recursive:true);}
 });
}
