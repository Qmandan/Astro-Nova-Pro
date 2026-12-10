import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/offline_install.dart';

void main(){
 test('old stages are removed from root and asteroid directories',() async {
  final root=await Directory.systemTemp.createTemp('recovery-old-');
  try{
   final a=await Directory('${root.path}/.offline-old').create();
   final b=await Directory('${root.path}/ast0/.import-old').create(recursive:true);
   final backup=await File('${root.path}/sepl_18.se1.backup.hash').writeAsString('backup');
   expect(await cleanInterruptedOfflineStages(root,now:DateTime.now().add(const Duration(hours:25))),2);
   expect(await a.exists(),isFalse);
   expect(await b.exists(),isFalse);
   expect(await backup.readAsString(),'backup');
  }finally{await root.delete(recursive:true);}
 });
 test('recovery preserves fresh stages, active files and backups',() async {
  final root=await Directory.systemTemp.createTemp('recovery-');
  try{
   final fresh=await Directory('${root.path}/.offline-fresh').create();
   final active=await File('${root.path}/sepl_18.se1').writeAsString('active');
   final backup=await File('${root.path}/sepl_18.se1.backup.hash').writeAsString('backup');
   final unrelated=await Directory('${root.path}/other').create();
   expect(await cleanInterruptedOfflineStages(root),0);
   expect(await fresh.exists(),isTrue);
   expect(await unrelated.exists(),isTrue);
   expect(await active.readAsString(),'active');
   expect(await backup.readAsString(),'backup');
  }finally{await root.delete(recursive:true);}
 });
 test('missing directory requires no recovery',() async {
  final root=await Directory.systemTemp.createTemp('recovery-');
  try{expect(await cleanInterruptedOfflineStages(Directory('${root.path}/missing')),0);}
  finally{await root.delete(recursive:true);}
 });
}
