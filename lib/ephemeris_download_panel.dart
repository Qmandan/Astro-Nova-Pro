import 'package:file_picker/file_picker.dart';
import 'ephemeris_backup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import 'catalog.dart';
import 'ephemeris_download.dart';
import 'ephemeris_store.dart';
import 'ephemeris_audit.dart';
import 'ephemeris_verify.dart';
class EphemerisDownloadPanel extends StatefulWidget {
 const EphemerisDownloadPanel({super.key});
 @override State<EphemerisDownloadPanel> createState()=>_Panel();
}
class _Panel extends State<EphemerisDownloadPanel>{
 final year=TextEditingController(text:DateTime.now().year.toString()), numbers=TextEditingController();
 final search=TextEditingController();
 List<CatalogEntry> catalog=[]; Set<int> selected={}; Set<String> installed={}; bool loading=false;
 Future<void> refresh() async {
  setState(()=>loading=true);
  try {final dir=await EphemerisStore.directory();
   final entries=await compute(readDownloadCatalog,dir.path);
   final files=(await EphemerisStore.inventory(dir)).toSet();
   if(mounted)setState((){catalog=entries;installed=files;});
  }catch(e){if(mounted)setState(()=>status='$e');}
  finally{if(mounted)setState(()=>loading=false);}
 }
 void applySelection(){numbers.text=(selected.toList()..sort()).join(', ');}
 DownloadManager? manager; String status=''; double? progress; bool busy=false;
 @override void dispose(){manager?.cancel();year.dispose();numbers.dispose();search.dispose();super.dispose();}
 Future<void> run() async {
  final y=int.tryParse(year.text);final ids=numbers.text.trim().isEmpty?<int?>[]:numbers.text.trim().split(RegExp(r'[,;\s]+')).map(int.tryParse).toList();
  if(y==null||y<1||y>9999||ids.length>50||ids.any((n)=>n==null||n<1||n>9999999)){setState(()=>status='Geçersiz yıl veya asteroid numarası (en fazla 50).');return;}
  final m=DownloadManager();manager=m;setState((){busy=true;status='';progress=null;});
  void log(String s){if(mounted)setState(()=>status+='$s\n');}
  try{final dir=await EphemerisStore.directory();
   final groups=<List<String>>[for(final f in basicFiles(y))[f],for(final n in ids)asteroidFileCandidates(n!,y)];
   final done=<String>{};
   for(final group in groups){if(m.cancelled)break;if(group.any(done.contains))continue;
    Object? last;bool ok=false;
    for(final f in group){if(m.cancelled)break;try{log(await m.fetch(dir,f,(received,total){if(mounted)setState(()=>progress=total>0?received/total:null);}));done.add(f);ok=true;break;}catch(e){last=e;}}
    if(!ok&&!m.cancelled)log('Başarısız: ${group.join(" / ")} — $last');
   }if(m.cancelled)log('İptal edildi.');
  }catch(e){log('$e');}finally{m.close();manager=null;if(mounted){setState(()=>busy=false);await refresh();}}
 }
 Future<void> verify() async {
  final y=int.tryParse(year.text);
  final ids=numbers.text.trim().isEmpty?<int?>[]:numbers.text.trim().split(RegExp(r'[,;\s]+')).map(int.tryParse).toList();
  if(y==null||y<1||y>9999||ids.length>50||ids.any((n)=>n==null||n<1||n>9999999)){setState(()=>status='Geçersiz yıl veya MPC numarası.');return;}
  setState((){busy=true;status='Doğrulama yapılıyor…';});
  try{final dir=await EphemerisStore.directory();final result=await compute(verifyEphemeris,<String,dynamic>{'path':dir.path,'year':y,'ids':ids.cast<int>().toList()});if(mounted)setState(()=>status=result.join('\n'));}
  catch(e){if(mounted)setState(()=>status='$e');}finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> backup(bool restore) async {
  setState(()=>busy=true);
  try {
   final path=await FilePicker.platform.getDirectoryPath();
   if(path==null)return;
   final local=await EphemerisStore.directory();
   final n=restore?await importEphemeris(Directory(path),local):await exportEphemeris(local,Directory(path));
   if(mounted)setState(()=>status='$n dosya ${restore?'geri yüklendi (mevcut dosyalar korundu)':'astro_ephemeris_ klasörüne yedeklendi'}.');
  }catch(e){if(mounted)setState(()=>status='$e');}finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Efemeris indirme merkezi'),children:[TextField(controller:year,enabled:!busy,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Yıl')),TextField(controller:numbers,enabled:!busy,decoration:const InputDecoration(labelText:'MPC numaraları (virgülle ayırın)')),OutlinedButton(onPressed:busy||loading?null:refresh,child:const Text('Yerel asteroid kataloğunu yükle / yenile')),
 if(loading)const LinearProgressIndicator(),
 if(catalog.isNotEmpty)...[
 TextField(controller:search,enabled:!busy,onChanged:(_)=>setState((){}),decoration:const InputDecoration(labelText:'Asteroid adı veya MPC numarası')),
 Text('${catalog.length} katalog kaydı • ${selected.length}/50 seçili'),
 TextButton(onPressed:busy?null:()=>setState((){selected.clear();applySelection();}),child:const Text('Seçimi temizle')),
 SizedBox(height:260,child:ListView(children:[for(final e in catalog.where((e)=>e.name.toLowerCase().contains(search.text.trim().toLowerCase())||e.number.toString().startsWith(search.text.trim())).take(100))CheckboxListTile(value:selected.contains(e.number),title:Text('${e.number} ${e.name}'),subtitle:Text(asteroidFileCandidates(e.number!,int.tryParse(year.text)??DateTime.now().year).any(installed.contains)?'Dosya mevcut (kapsam doğrulanmadı)':'Dosya eksik'),onChanged:busy?null:(v)=>setState((){if(v==true){if(selected.length<50)selected.add(e.number!);}else{selected.remove(e.number);}applySelection();}))])),
 const Text('İlk 100 eşleşme gösterilir. Katalog seçimi MPC alanını günceller.')],
 const Text('Kaynak: Swiss Ephemeris GitHub. Bazı asteroid dosyaları bu kaynakta bulunmayabilir. Mevcut dosyalar değiştirilmez.'),FilledButton(onPressed:busy?null:run,child:const Text('Temel dosyaları ve asteroidleri indir')),if(busy)...[LinearProgressIndicator(value:progress),TextButton(onPressed:()=>manager?.cancel(),child:const Text('İptal'))],OutlinedButton(onPressed:busy?null:verify,child:const Text('SHA256 ve tarih örneklerini denetle')),OutlinedButton(onPressed:busy||loading?null:()=>backup(false),child:const Text('Çevrimdışı paket oluştur')),OutlinedButton(onPressed:busy||loading?null:()=>backup(true),child:const Text('Paketi geri yükle')),SelectableText(status)]);
}

List<CatalogEntry> readDownloadCatalog(String path){
 final entries=<int,CatalogEntry>{for(final n in asteroidNames.keys)n:asteroid(n)};
 if(File('$path/seasnam.txt').existsSync()){for(final e in loadAsteroidNames(path)){if(e.number!<=9999999)entries[e.number!]=e;}}
 return entries.values.toList()..sort((a,b)=>a.number!.compareTo(b.number!));
}
