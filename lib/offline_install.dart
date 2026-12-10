import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'ephemeris_store.dart';
import 'ephemeris.dart';
import 'ephemeris_probe.dart';
import 'extra_points.dart';

class OfflineInstallResult {
 final String message;
 final bool nativeVerified;
 const OfflineInstallResult(this.message,this.nativeVerified);
}

Future<String> installOfflineEphemeris({bool repair=false}) async =>
 (await installOfflineEphemerisResult(repair:repair)).message;

Future<OfflineInstallResult> installOfflineEphemerisResult({bool repair=false}) async {
 final root=await EphemerisStore.directory();
 final summary=await installEphemerisFiles(root,rootBundle,repair:repair);
 try {
  final date=DateTime.utc(2000,1,1,12);
  final messages=<String>[];
  void verify(EngineSettings settings){
   probeEphemeris(Ephemeris(),settings,date);
   final extra=calculateExtra(date,root.path,settings:settings);
   if(extra.errors.isNotEmpty||extra.positions.length!=extraBodies.length+fixedStars.length){
    throw StateError('${settings.mode.name}: özel gök cismi kontrolü başarısız: ${extra.errors}');
   }
   messages.add('${settings.mode.name}: gezegenler ve ${extra.positions.length} özel nokta doğrulandı.');
  }
  verify(EngineSettings(mode:EphemerisMode.swiss,path:root.path));
  for(final name in await EphemerisStore.inventory(root)){
   if(RegExp(r'^de[0-9]+\.eph
 } catch(e) {
  return OfflineInstallResult('$summary Native hesaplama kontrolü başarısız: $e',false);
 }
}

Future<String> installEphemerisFiles(Directory root,AssetBundle bundle,{bool repair=false}) => EphemerisStore.exclusive(()=>_installEphemerisFiles(root,bundle,repair:repair));

Future<String> _installEphemerisFiles(Directory root,AssetBundle bundle,{bool repair=false}) async {
 await cleanInterruptedOfflineStages(root);
 final rows=jsonDecode(await bundle.loadString('assets/ephemeris/manifest.json')) as List;
 var installed=0, existing=0, conflicts=0, repaired=0;
 for(final row in rows){
  final path=row['path'] as String;
  if(!RegExp(r'^(ast[0-9]+/)?[a-zA-Z0-9_.]+$').hasMatch(path)||path.contains('..'))throw FormatException('Geçersiz dosya yolu');
  final file=File('${root.path}/$path');
  final hash=row['sha256'] as String;
  String? previousHash;
  if(await file.exists()){
   previousHash=(await sha256.bind(file.openRead()).first).toString();
   if(previousHash==hash){existing++;continue;}
   if(!repair){conflicts++;continue;}
  }
  final data=await bundle.load('assets/ephemeris/$path');
  final bytes=data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
  if(bytes.length!=row['size']||sha256.convert(bytes).toString()!=hash)throw StateError('$path: veri doğrulanamadı');
  await file.parent.create(recursive:true);
  final staging=await file.parent.createTemp('.offline-');
  final temp=File('${staging.path}/payload');
  try{
  await temp.writeAsBytes(bytes,flush:true);
  if((await sha256.bind(temp.openRead()).first).toString()!=hash)throw StateError('Geçici dosya doğrulanamadı: $path');
  if(await file.exists()){
   if(!repair||previousHash==null||(await sha256.bind(file.openRead()).first).toString()!=previousHash){await temp.delete();conflicts++;continue;}
   final backup=File('${file.path}.backup.$previousHash');
   if(!await backup.exists())await file.copy(backup.path);
   if((await sha256.bind(backup.openRead()).first).toString()!=previousHash){await temp.delete();throw StateError('Yedek doğrulanamadı: $path');}
   await temp.rename(file.path);repaired++;
  }else{await temp.rename(file.path);installed++;}
  }finally{await staging.delete(recursive:true);}
 }
 return '$installed kuruldu, $existing doğrulandı, $conflicts farklı mevcut dosya korundu, $repaired onarıldı (yedekli).';
}

Future<int> cleanInterruptedOfflineStages(Directory root,{DateTime? now}) async {
 if(!await root.exists())return 0;
 var removed=0;
 final parents=<Directory>[root];
 await for(final entry in root.list(followLinks:false)){
  if(entry is Directory&&RegExp(r'^ast[0-9]+$').hasMatch(entry.path.split(Platform.pathSeparator).last))parents.add(entry);
 }
 for(final parent in parents){
  await for(final entry in parent.list(followLinks:false)){
   final name=entry.path.split(Platform.pathSeparator).last;
   if(entry is Directory&&(name.startsWith('.offline-')||name.startsWith('.import-'))){
    // Only remove abandoned stages, not potentially active external operations.
    final age=(now??DateTime.now()).difference((await entry.stat()).modified);
    if(age.inHours>=24){await entry.delete(recursive:true);removed++;}
   }
  }
 }
 return removed;
}
).hasMatch(name)){
    verify(EngineSettings(mode:EphemerisMode.jpl,path:root.path,jplFile:name));
   }
  }
  return OfflineInstallResult('$summary ${messages.join(" ")}',true);
 } catch(e) {
  return OfflineInstallResult('$summary Swiss hesaplama kontrolü başarısız: $e',false);
 }
}

Future<String> installEphemerisFiles(Directory root,AssetBundle bundle,{bool repair=false}) => EphemerisStore.exclusive(()=>_installEphemerisFiles(root,bundle,repair:repair));

Future<String> _installEphemerisFiles(Directory root,AssetBundle bundle,{bool repair=false}) async {
 await cleanInterruptedOfflineStages(root);
 final rows=jsonDecode(await bundle.loadString('assets/ephemeris/manifest.json')) as List;
 var installed=0, existing=0, conflicts=0, repaired=0;
 for(final row in rows){
  final path=row['path'] as String;
  if(!RegExp(r'^(ast[0-9]+/)?[a-zA-Z0-9_.]+$').hasMatch(path)||path.contains('..'))throw FormatException('Geçersiz dosya yolu');
  final file=File('${root.path}/$path');
  final hash=row['sha256'] as String;
  String? previousHash;
  if(await file.exists()){
   previousHash=(await sha256.bind(file.openRead()).first).toString();
   if(previousHash==hash){existing++;continue;}
   if(!repair){conflicts++;continue;}
  }
  final data=await bundle.load('assets/ephemeris/$path');
  final bytes=data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
  if(bytes.length!=row['size']||sha256.convert(bytes).toString()!=hash)throw StateError('$path: veri doğrulanamadı');
  await file.parent.create(recursive:true);
  final staging=await file.parent.createTemp('.offline-');
  final temp=File('${staging.path}/payload');
  try{
  await temp.writeAsBytes(bytes,flush:true);
  if((await sha256.bind(temp.openRead()).first).toString()!=hash)throw StateError('Geçici dosya doğrulanamadı: $path');
  if(await file.exists()){
   if(!repair||previousHash==null||(await sha256.bind(file.openRead()).first).toString()!=previousHash){await temp.delete();conflicts++;continue;}
   final backup=File('${file.path}.backup.$previousHash');
   if(!await backup.exists())await file.copy(backup.path);
   if((await sha256.bind(backup.openRead()).first).toString()!=previousHash){await temp.delete();throw StateError('Yedek doğrulanamadı: $path');}
   await temp.rename(file.path);repaired++;
  }else{await temp.rename(file.path);installed++;}
  }finally{await staging.delete(recursive:true);}
 }
 return '$installed kuruldu, $existing doğrulandı, $conflicts farklı mevcut dosya korundu, $repaired onarıldı (yedekli).';
}

Future<int> cleanInterruptedOfflineStages(Directory root,{DateTime? now}) async {
 if(!await root.exists())return 0;
 var removed=0;
 final parents=<Directory>[root];
 await for(final entry in root.list(followLinks:false)){
  if(entry is Directory&&RegExp(r'^ast[0-9]+$').hasMatch(entry.path.split(Platform.pathSeparator).last))parents.add(entry);
 }
 for(final parent in parents){
  await for(final entry in parent.list(followLinks:false)){
   final name=entry.path.split(Platform.pathSeparator).last;
   if(entry is Directory&&(name.startsWith('.offline-')||name.startsWith('.import-'))){
    // Only remove abandoned stages, not potentially active external operations.
    final age=(now??DateTime.now()).difference((await entry.stat()).modified);
    if(age.inHours>=24){await entry.delete(recursive:true);removed++;}
   }
  }
 }
 return removed;
}
