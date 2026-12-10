import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris_store.dart';
void main(){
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
