import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris_store.dart';

void main(){
 test('inventory lists only canonical ephemeris paths',() async {
  final root=await Directory.systemTemp.createTemp('ephe-inventory-');
  try{
   for(final name in ['de440.eph','sepl_18.se1','ast0/se00001.se1','sepl_18.se1.backup.abc','semo_18.se1.offline.part','.import-abcd/payload','.offline-abcd/sepl_18.se1','wrong/sepl_18.se1']){
    final file=File('${root.path}/$name');
    await file.parent.create(recursive:true);
    await file.writeAsString('test');
   }
   expect(await EphemerisStore.inventory(root),['ast0/se00001.se1','de440.eph','sepl_18.se1']);
  }finally{await root.delete(recursive:true);}
 });
}
