import 'catalog.dart';
import 'star_events.dart';
import 'research.dart';
class DailyParanReport {
 final List<String> matches,errors;
 DailyParanReport(this.matches,this.errors);
}
const planetNames=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn','Uranüs','Neptün','Plüton'];
DailyParanReport dailyParans(DateTime date,String path,double lat,double lon,List<CatalogEntry> entries,double tolerance,{bool refraction=true}) {
 if(!tolerance.isFinite||tolerance<0||tolerance>30||entries.length>20)throw ArgumentError('En fazla 20 gösterge, 0–30 dakika tolerans');
 final d=date.toUtc(),start=DateTime.utc(d.year,d.month,d.day),end=start.add(const Duration(days:1));
 final errors=<String>[],matches=<String>[],all=<String,List<StarEvent>>{};
 void collect(String key,CatalogEntry e,int? id){
 final pad=Duration(milliseconds:(tolerance*60000).ceil());
 final events=<StarEvent>[];
 for(final t in [start.subtract(pad),start.add(const Duration(hours:12)),end]){
 for(final x in starEvents(e,t,path,lat,lon,bodyId:id,refraction:refraction)){
 if(x.utc==null||!events.any((y)=>y.label==x.label&&y.utc!=null&&y.utc!.difference(x.utc!).inSeconds.abs()<2))events.add(x);
 }}
 all[key]=events.where((x)=>x.utc!=null&&!x.utc!.isBefore(start.subtract(pad))&&x.utc!.isBefore(end.add(pad))).toList();
 errors.addAll(events.where((x)=>x.error!=null).map((x)=>'$key / ${x.label}: ${x.error}'));
 }
 for(var i=0;i<planetNames.length;i++){collect(planetNames[i],CatalogEntry(planetNames[i],''),i);}
 for(final e in entries){collect(e.name+' (${e.key})',e,e.number==null?null:swissId(e.number!));}
 for(final e in entries.where((x)=>x.number==null)){
 final key=e.name+' (${e.key})';
 for(final b in all.keys){if(b==key)continue;if(entries.any((x)=>x.number==null&&b==x.name+' (${x.key})')&&key.compareTo(b)>0)continue;
 for(final m in compareEvents(all[key]!,all[b]!,tolerance)){
 if(!m.firstUtc.isBefore(start)&&m.firstUtc.isBefore(end)||!m.secondUtc.isBefore(start)&&m.secondUtc.isBefore(end)) matches.add('$key ${m.first} / $b ${m.second}: ${m.firstUtc.toIso8601String()} / ${m.secondUtc.toIso8601String()} • ${m.minutes.toStringAsFixed(2)} dk');
 }
 }
 }
 return DailyParanReport(matches,errors);
}
