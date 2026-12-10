import 'dart:io';
import 'ephemeris_store.dart';
import 'ephemeris_audit.dart';

const source = 'https://raw.githubusercontent.com/aloistr/swisseph/master/ephe/';
List<String> basicFiles(int year) => ['sepl_${ephemerisPeriod(year)}.se1','semo_${ephemerisPeriod(year)}.se1','seas_${ephemerisPeriod(year)}.se1','sefstars.txt','seasnam.txt'];
class DownloadManager {
 final HttpClient client=HttpClient()..connectionTimeout=const Duration(seconds:30);
 bool cancelled=false;
 void cancel(){cancelled=true;client.close(force:true);}
 Future<String> fetch(Directory dir,String relative,void Function(int,int) progress) async {
  if(cancelled) throw StateError('İptal edildi');
  final name=relative.split('/').last;
  if(ephemerisRelativePath(name)!=relative || name.endsWith('.eph')) throw FormatException('Geçersiz dosya yolu');
  final target=File('${dir.path}/$relative');
  if(await target.exists() && await target.length()>0)return 'Mevcut: $relative';
  await target.parent.create(recursive:true);
  final temp=File('${target.path}.download.part');
  try {
   final req=await client.getUrl(Uri.parse('$source$relative'));
   req.followRedirects=false;
   final res=await req.close().timeout(const Duration(seconds:45));
   if(res.statusCode!=200)throw HttpException('HTTP ${res.statusCode}: $relative');
   final total=res.contentLength;
   const limit=100*1024*1024;
   if(total>limit)throw StateError('Dosya boyutu sınırı aşıldı');
   var count=0; final sink=temp.openWrite();
   try {await for(final chunk in res.timeout(const Duration(seconds:45))){
    if(cancelled)throw StateError('İptal edildi');
    count+=chunk.length;if(count>limit)throw StateError('Dosya boyutu sınırı aşıldı');
    sink.add(chunk);progress(count,total);
   } await sink.flush();} finally {await sink.close();}
   if(cancelled||count==0||(total>=0&&count!=total))throw StateError('Eksik indirme');
   final handle=await temp.open(); late List<int> prefix;
   try {prefix=await handle.read(256);} finally {await handle.close();}
   final header=String.fromCharCodes(prefix).trimLeft().toLowerCase();
   if(header.startsWith('<')||header.startsWith('version https://git-lfs'))throw FormatException('Geçersiz veri yanıtı');
   if(name.endsWith('.se1')&&!header.startsWith('swiss ephemeris'))throw FormatException('Swiss Ephemeris başlığı bulunamadı');
   await temp.rename(target.path);return 'İndirildi: $relative';
  } finally {if(await temp.exists())await temp.delete();}
 }
 void close()=>client.close(force:true);
}
