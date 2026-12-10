import 'dart:io';
import 'package:crypto/crypto.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
import 'ephemeris.dart';
import 'ephemeris_audit.dart';

Future<List<String>> verifyEphemeris(Map<String,dynamic> request) async {
 final path=request['path'] as String, year=request['year'] as int;
 final ids=(request['ids'] as List).cast<int>();
 final entries=ids.map(asteroid).toList();
 final output=<String>[];
 final files=<String>{'sepl_${ephemerisPeriod(year)}.se1','semo_${ephemerisPeriod(year)}.se1','sefstars.txt','seasnam.txt',for(final n in ids)...asteroidFileCandidates(n,year)};
 for(final name in files){
  final file=File('$path/$name');
  try {if(!await file.exists())continue;
   final size=await file.length();
   if(size==0){output.add('$name: BOŞ DOSYA');continue;}
   final digest=await sha256.bind(file.openRead()).first;
   output.add('$name: $size bayt • SHA256 $digest (referansla karşılaştırılmadı)');
  }catch(e){output.add('$name: okunamadı: $e');}
 }
 for(final date in [DateTime.utc(year,1,1),DateTime.utc(year,7,1),DateTime.utc(year,12,31,23,59)]){
  output.add('UTC ${date.toIso8601String()}');
  try {Ephemeris().calculate(date,0,0,'E',mode:EphemerisMode.swiss,path:path);output.add('Gezegenler: Swiss motoru başarılı');}catch(e){output.add('Gezegenler: doğrulanamadı: $e');}
  try {final report=calculateCatalog(date,path,[...entries,CatalogEntry('Sirius','Sirius')]);
   for(final p in report.positions){output.add('${p.entry.name}: hesaplandı (${p.backend})');}
   output.addAll(report.errors.values);
  }catch(e){output.add('Katalog: doğrulanamadı: $e');}
 }
 return output;
}
