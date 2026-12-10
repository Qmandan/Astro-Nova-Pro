import 'dart:convert';
import 'catalog_engine.dart';
String encodeGroups(Map<String,List<String>> groups)=>jsonEncode(groups);
Map<String,List<String>> decodeGroups(String raw){final data=jsonDecode(raw) as Map<String,dynamic>;return data.map((k,v)=>MapEntry(k,List<String>.from(v as List)));}
String catalogCsv(CatalogReport report){
 String cell(Object v)=>'"${v.toString().replaceAll('"','""')}"';
 final rows=<List<Object>>[['key','name','longitude','latitude','speed','declination','RA','backend','error'],for(final p in report.positions)[p.entry.key,p.entry.name,p.longitude,p.latitude,p.speed,p.declination,p.ra,p.backend,''],for(final e in report.errors.entries)[e.key,'','','','','','','',e.value]];
 return rows.map((r)=>r.map(cell).join(',')).join('\r\n');
}
