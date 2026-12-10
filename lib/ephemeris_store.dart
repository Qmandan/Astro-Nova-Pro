import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';

String? ephemerisRelativePath(String name) {
 final lower=name.toLowerCase();
 if(lower=='linux_p1550p2650.440')return 'de440.eph';
 if(RegExp(r'^de[0-9]+\.eph$').hasMatch(lower)) return lower;
 if(lower=='sefstars.txt'||lower=='seasnam.txt'||lower=='seorbel.txt'||lower=='seleapsec.txt') return lower;
 final asteroid=RegExp(r'^s(e|[0-9])([0-9]+)s?\.se1$').firstMatch(lower);
 if(asteroid!=null && RegExp(r'^(se[0-9]{5}|s[0-9]{6,})s?\.se1$').hasMatch(lower)) {
  final n=int.parse(lower.substring(lower.startsWith('se')?2:1).split(RegExp(r'[s.]')).first);
  return 'ast${n~/1000}/$lower';
 }
 if(RegExp(r'^se(pl|mo|as)_m?[0-9]+\.se1$').hasMatch(lower)) return lower;
 return null;
}
Future<void> validateImportedEphemeris(File file,String relative,Map<String,String> trustedHashes) async {
 final expected=trustedHashes[relative]??(relative=='de440.eph'?'29915576d0a6555766b99485ac3056ee415e86df4fce282611c31afb329ad062':null);
 if(expected==null)throw StateError('Dosya için doğrulanmış paket referansı yok: $relative');
 final actual=(await sha256.bind(file.openRead()).first).toString();
 if(actual!=expected)throw StateError('Efemeris dosyası paket referansıyla uyuşmuyor: $relative');
}
class EphemerisStore {
 static Future<void> _pending=Future<void>.value();
 static Future<T> exclusive<T>(Future<T> Function() operation){
  final result=_pending.then((_)=>operation());
  _pending=result.then<void>((_) {},onError:(Object error,StackTrace stack){});
  return result;
 }
 static Future<Directory> directory() async {
  final root=await getApplicationSupportDirectory();
  return Directory('${root.path}/ephemeris').create(recursive:true);
 }
 static Future<List<String>> inventory(Directory dir) async {
  final files=<String>[];
  await for(final e in dir.list(recursive:true,followLinks:false)) {
   if(e is File){
    final relative=e.path.substring(dir.path.length+1);
    final name=relative.split(Platform.pathSeparator).last;
    if(ephemerisRelativePath(name)==relative)files.add(relative);
   }
  }
  return files..sort();
 }
 static Future<List<String>> importFiles(Directory dir) async {
  final picked=await FilePicker.platform.pickFiles(allowMultiple:true,type:FileType.any,withData:false);
  return exclusive(() async {
  final messages=<String>[];
  for(final item in picked?.files??<PlatformFile>[]) {
   final relative=ephemerisRelativePath(item.name);
   if(relative==null||item.path==null||item.size==0){messages.add('${item.name}: reddedildi');continue;}
   final target=File('${dir.path}/$relative');
   try {
    final rows=jsonDecode(await rootBundle.loadString('assets/ephemeris/manifest.json')) as List;
    final hashes=<String,String>{for(final row in rows) row['path'] as String:row['sha256'] as String};
    await target.parent.create(recursive:true);
    final source=File(item.path!);
    if(await source.length()!=item.size)throw StateError('Kaynak dosya boyutu uyuşmuyor');
    final staging=await target.parent.createTemp('.import-');
    try {
     final temp=await source.copy('${staging.path}/payload');
     if(await temp.length()!=item.size)throw StateError('Aktarılan dosya boyutu uyuşmuyor');
     await validateImportedEphemeris(temp,relative,hashes);
     if(await target.exists()){
      final previous=(await sha256.bind(target.openRead()).first).toString();
      final incoming=(await sha256.bind(temp.openRead()).first).toString();
      if(previous!=incoming)throw StateError('Farklı mevcut dosya korunuyor: $relative');
     }else{
      await temp.rename(target.path);
     }
    } finally {await staging.delete(recursive:true);}
    messages.add('$relative: aktarıldı');
   } catch(e){messages.add('${item.name}: $e');}
  }
  return messages;
  });
 }
}
