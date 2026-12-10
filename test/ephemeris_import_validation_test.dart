import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris_store.dart';
void main(){
 test('Original NASA DE440 filename maps to Swiss JPL filename',(){
  expect(ephemerisRelativePath('linux_p1550p2650.440'),'de440.eph');
  expect(ephemerisRelativePath('LINUX_P1550P2650.440'),'de440.eph');
  expect(ephemerisRelativePath('de440.eph'),'de440.eph');
  expect(ephemerisRelativePath('de440.bsp'),isNull);
  expect(ephemerisRelativePath('../de440.eph'),isNull);
 });
 test('Untrusted JPL payloads are rejected',() async {
  final dir=await Directory.systemTemp.createTemp('jpl-import');
  try{
   final file=File('${dir.path}/payload');
   for(final payload in ['','DAF/SPK','arbitrary data']){
    await file.writeAsString(payload);
    await expectLater(validateImportedEphemeris(file,'de440.eph',{}),throwsStateError);
    await expectLater(validateImportedEphemeris(file,'de442.eph',{}),throwsStateError);
   }
  }finally{await dir.delete(recursive:true);}
 });
 test('Only matching trusted content passes import validation',()async{
  final dir=await Directory.systemTemp.createTemp('import-validation');
  try{
   final file=File('${dir.path}/payload');
   final hashes={'sepl_18.se1':sha256.convert(utf8.encode('good')).toString()};
   await file.writeAsString('good');
   await validateImportedEphemeris(file,'sepl_18.se1',hashes);
   await expectLater(validateImportedEphemeris(file,'de440.eph',hashes),throwsStateError);
   await file.writeAsString('bad!');
   await expectLater(validateImportedEphemeris(file,'sepl_18.se1',hashes),throwsStateError);
  }finally{await dir.delete(recursive:true);}
 });
}
