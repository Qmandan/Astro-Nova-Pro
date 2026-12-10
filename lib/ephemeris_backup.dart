import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'ephemeris_store.dart';

// Portable directory bundle; no archive extraction or network required.
Future<String> digest(File f) async => (await sha256.bind(f.openRead()).first).toString();
bool validRelative(String p) => ephemerisRelativePath(p.split('/').last)==p;
Future<int> exportEphemeris(Directory source, Directory parent) async {
 final bundle=await parent.createTemp('astro_ephemeris_');
 final entries=<Map<String,dynamic>>[];
 try {
  for(final p in await EphemerisStore.inventory(source)) {
   if(!validRelative(p))continue;
   final f=File('${source.path}/$p');
   if(await f.length()==0)continue;
   final target=File('${bundle.path}/$p');
   await target.parent.create(recursive:true);
   await f.copy(target.path);
   entries.add({'path':p,'size':await target.length(),'sha256':await digest(target)});
  }
  if(entries.isEmpty)throw StateError('Yedeklenecek veri yok.');
  await File('${bundle.path}/manifest.json').writeAsString(jsonEncode({'version':1,'files':entries}),flush:true);
  return entries.length;
 }catch(e){await bundle.delete(recursive:true);rethrow;}
}
Future<int> importEphemeris(Directory bundle,Directory target) async {
 final manifest=File('${bundle.path}/manifest.json');
 if(await manifest.length()>16000000)throw FormatException('Manifest çok büyük.');
 final data=jsonDecode(await manifest.readAsString());
 if(data['version']!=1||data['files'] is! List)throw FormatException('Paket sürümü geçersiz.');
 final seen=<String>{};
 final entries=data['files'] as List;
 // Validate every entry before copying anything.
 for(final e in entries){
  final p=e['path'];
  if(p is! String||!validRelative(p)||!seen.add(p))throw FormatException('Geçersiz dosya yolu.');
  final f=File('${bundle.path}/$p');
  if(!await f.exists()||await f.length()!=e['size']||await f.length()==0||await digest(f)!=e['sha256'])throw FormatException('Bütünlük hatası: $p');
 }
 int count=0;
 for(final e in entries){
  final p=e['path'] as String;final f=File('${target.path}/$p');
  if(await f.exists())continue;
  await f.parent.create(recursive:true);
  final tmp=File('${f.path}.backup-part');
  try{await File('${bundle.path}/$p').copy(tmp.path);if(await digest(tmp)!=e['sha256'])throw FormatException('Kopyalama hatası: $p');await tmp.rename(f.path);count++;}finally{if(await tmp.exists())await tmp.delete();}
 }
 return count;
}
