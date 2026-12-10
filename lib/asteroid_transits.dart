import 'analysis.dart';
import 'catalog_engine.dart';
import 'ephemeris.dart';
class TransitEvent {
 final DateTime utc; final String moving,target; final int angle; final bool retro, isReturn;
 TransitEvent(this.utc,this.moving,this.target,this.angle,this.retro,this.isReturn);
}
double delta(double x)=>norm(x+180)-180;
List<TransitEvent> scanAsteroids(DateTime start,DateTime end, List<Planet> Function(DateTime) sample, List<Planet> targets, Set<String> asteroidKeys, {Set<int> angles=const {0,60,90,120,180}}){
 if(!start.isUtc||!end.isUtc||!end.isAfter(start)||end.difference(start)>const Duration(days:366))throw ArgumentError('UTC aralığı en fazla 366 gün');
 final out=<TransitEvent>[]; final seen=<String>{};
 var a=start; var pa=sample(a);
 while(a.isBefore(end)){
 final next=a.add(const Duration(hours:3)), b=next.isAfter(end)?end:next; final pb=sample(b);
 final cache=<DateTime,List<Planet>>{a:pa,b:pb};
 for(var i=0;i<pa.length;i++)for(final n in targets){
 final p=pa[i]; if(!asteroidKeys.contains(p.name)&&!asteroidKeys.contains(n.name))continue;
 for(final angle in angles)for(final offset in <double>{norm(n.longitude+angle),norm(n.longitude-angle)}){
 var lo=a,hi=b; var fl=delta(p.longitude-offset); final fr=delta(pb[i].longitude-offset);
 if((fl-fr).abs()>180 || (fl!=0&&fr!=0&&(fl>0)==(fr>0)))continue;
 if(fl==0){hi=lo;}else if(fr!=0){while(hi.difference(lo).inMilliseconds>1000){final mid=lo.add(Duration(milliseconds:hi.difference(lo).inMilliseconds~/2));final fm=delta(cache.putIfAbsent(mid,()=>sample(mid))[i].longitude-offset);if(fm==0){hi=mid;break;}if((fm>0)==(fl>0)){lo=mid;fl=fm;}else{hi=mid;}}}
 final key='${p.name}|${n.name}|$angle|${hi.millisecondsSinceEpoch~/1000}'; if(!seen.add(key))continue;
 out.add(TransitEvent(hi,p.name,n.name,angle,cache.putIfAbsent(hi,()=>sample(hi))[i].speed<0,angle==0&&p.name==n.name&&asteroidKeys.contains(p.name)));
 }
 }
 a=b;pa=pb;
 }
 out.sort((a,b)=>a.utc.compareTo(b.utc));return out;
}
List<TransitEvent> catalogTransits(DateTime start,DateTime end,String path,ChartData natal,CatalogReport report,double lat,double lon,String system){
 final entries=report.positions.where((p)=>p.entry.number!=null).map((p)=>p.entry).toList();
 if(entries.isEmpty||entries.length>12)throw ArgumentError('1–12 asteroid seçin');
 final keys=entries.map((e)=>e.key).toSet(); final engine=Ephemeris();
 final targets=[...natal.planets,...report.positions.where((p)=>p.entry.number!=null).map((p)=>Planet(p.entry.key,p.longitude,p.speed))];
 return scanAsteroids(start,end,(t){final r=calculateCatalog(t,path,entries,ayanamsa:natal.settings.ayanamsa);if(r.errors.isNotEmpty)throw StateError(r.errors.values.join('\n'));return [...natal.settings.calculate(engine,t,lat,lon,system).planets,...r.positions.map((p)=>Planet(p.entry.key,p.longitude,p.speed))];},targets,keys);
}
