import 'dart:io';
import 'catalog.dart';

String ephemerisPeriod(int year) {
 final start=(year/600).floor()*600;
 final digits=(start.abs()~/100).toString().padLeft(2,'0');
 return '${start<0?'m':''}$digits';
}
List<String> asteroidFileCandidates(int n,int year){
 if(const [1,2,3,4,2060,5145].contains(n))return ['seas_${ephemerisPeriod(year)}.se1'];
 final stem=n<100000?'se${n.toString().padLeft(5,'0')}':'s$n';
 return ['ast${n~/1000}/$stem.se1','ast${n~/1000}/${stem}s.se1'];
}
List<String> auditEphemeris(String path,DateTime utc,List<CatalogEntry> entries){
 final period=ephemerisPeriod(utc.year),out=<String>[];
 bool exists(String relative){final f=File('$path/$relative');return f.existsSync()&&f.lengthSync()>0;}
 for(final f in ['sepl_$period.se1','semo_$period.se1','sefstars.txt','seasnam.txt']){
 out.add('${exists(f)?'Mevcut':'Eksik'}: $f');
 }
 for(final e in entries){if(e.number==null)continue;final candidates=asteroidFileCandidates(e.number!,utc.year);out.add('${e.name}: ${candidates.any(exists)?'dosya mevcut':'dosya eksik'} (${candidates.join(' / ')})');}
 return out;
}
