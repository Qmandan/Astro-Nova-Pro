import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/offline_install.dart';

class TestBundle extends CachingAssetBundle {
 final bool corrupt;
 TestBundle({this.corrupt=false});
 @override Future<ByteData> load(String key) async {
  final bytes=utf8.encode(key.endsWith('manifest.json')
   ? jsonEncode([{'path':'sepl_18.se1','size':4,'sha256':sha256.convert(utf8.encode('good')).toString()}])
   : corrupt?'bad!':'good');
  return ByteData.sublistView(Uint8List.fromList(bytes));
 }
}
void main(){
 test('Missing files install; different files preserved unless repair requested',()async{
  final dir=await Directory.systemTemp.createTemp('repair-test');
  try{
   final file=File('${dir.path}/sepl_18.se1');
   await installEphemerisFiles(dir,TestBundle());
   expect(await file.readAsString(),'good');
   await file.writeAsString('custom');
   await installEphemerisFiles(dir,TestBundle());
   expect(await file.readAsString(),'custom');
   await installEphemerisFiles(dir,TestBundle(),repair:true);
   expect(await file.readAsString(),'good');
   final backup=File('${file.path}.backup.${sha256.convert(utf8.encode('custom'))}');
   expect(await backup.readAsString(),'custom');
   await installEphemerisFiles(dir,TestBundle(),repair:true);
   expect(await backup.readAsString(),'custom');
   await file.writeAsString('other');
   await expectLater(installEphemerisFiles(dir,TestBundle(corrupt:true),repair:true),throwsStateError);
   expect(await file.readAsString(),'other');
  }finally{await dir.delete(recursive:true);}
 });
}
