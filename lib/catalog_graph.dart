import 'catalog.dart';
import 'catalog_engine.dart';
import 'graph_ephemeris.dart';
class CatalogGraphResult {
 final List<GraphSample> samples;
 final Map<String,String> errors;
 final Map<String,int> retroSamples;
 CatalogGraphResult(this.samples,this.errors,this.retroSamples);
}
CatalogGraphResult scanCatalogGraph(DateTime start,DateTime end,List<CatalogEntry> entries,CatalogReport Function(DateTime) sample,{int hours=6}) {
 if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366)||end.difference(start)<const Duration(seconds:1)) throw ArgumentError('UTC aralığı 1 saniye–366 gün olmalı');
 if(entries.isEmpty||entries.length>20||![6,12,24].contains(hours)) throw ArgumentError('1–20 gösterge ve 6/12/24 saat aralığı seçin');
 final samples=<GraphSample>[],errors=<String,String>{},retro=<String,int>{};
 final keys=entries.map((e)=>e.key).toSet();
 for(var t=start;;){
 final r=sample(t);final positions=<String,double>{};
 for(final p in r.positions){if(!keys.contains(p.entry.key))continue;positions[p.entry.key]=p.longitude;if(p.entry.number!=null&&p.speed<0)retro.update(p.entry.key,(n)=>n+1,ifAbsent:()=>1);}
 for(final e in r.errors.entries){errors.putIfAbsent(e.key,()=> '${t.toIso8601String()}: ${e.value}');}
 samples.add(GraphSample(t,positions));if(t==end)break;final next=t.add(Duration(hours:hours));t=next.isAfter(end)?end:next;
 }
 return CatalogGraphResult(samples,errors,retro);
}
