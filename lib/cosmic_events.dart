import 'catalog.dart';
import 'star_events.dart';

class CosmicMatch {
 final String label;
 final DateTime starUtc, sunUtc;
 const CosmicMatch(this.label,this.starUtc,this.sunUtc);
 double get offsetMinutes=>starUtc.difference(sunUtc).inMilliseconds/60000;
}
List<CosmicMatch> matchCosmic(List<StarEvent> stars,List<StarEvent> sun,double tolerance){
 if(!tolerance.isFinite||tolerance<0||tolerance>120)throw ArgumentError('Tolerans 0–120 dakika');
 final out=<CosmicMatch>[];
 for(final a in stars){for(final b in sun){
 if(a.utc==null||b.utc==null||a.label!=b.label||!['Doğuş','Batış'].contains(a.label))continue;
 final m=CosmicMatch('Kozmik ${a.label.toLowerCase()}',a.utc!,b.utc!);
 if(m.offsetMinutes.abs()<=tolerance&&!out.any((x)=>x.label==m.label&&x.starUtc==m.starUtc&&x.sunUtc==m.sunUtc))out.add(m);
 }}
 return out..sort((a,b)=>a.starUtc.compareTo(b.starUtc));
}
class CosmicReport {final List<CosmicMatch> matches;final List<String> errors;const CosmicReport(this.matches,this.errors);}
CosmicReport scanCosmic(CatalogEntry star,DateTime start,String path,double lat,double lon,{int days=366,double tolerance=4,double altitude=0,double pressure=1013.25,double temperature=15,bool refraction=false}){
 if(star.number!=null||days<1||days>366||!tolerance.isFinite||tolerance<0||tolerance>120)throw ArgumentError('Geçersiz tarama');
 final end=start.add(Duration(days:days)),pad=Duration(milliseconds:(tolerance*60000).ceil());
 final errors=<String>{};
 List<StarEvent> collect(CatalogEntry e,int? id,DateTime first,DateTime last){
 final out=<StarEvent>[];
 for(var t=first;t.isBefore(last);t=t.add(const Duration(hours:12))){
 for(final x in starEvents(e,t,path,lat,lon,bodyId:id,altitude:altitude,pressure:pressure,temperature:temperature,refraction:refraction)){
 if(!['Doğuş','Batış'].contains(x.label))continue;
 if(x.utc==null){errors.add('${e.name} ${x.label}: ${x.error}');continue;}
 if(x.utc!.isBefore(first)||!x.utc!.isBefore(last))continue;
 if(!out.any((y)=>y.label==x.label&&y.utc!.difference(x.utc!).inMilliseconds.abs()<1000))out.add(x);
 }}return out;
 }
 final a=collect(star,null,start,end),b=collect(const CatalogEntry('Güneş',''),0,start.subtract(pad),end.add(pad));
 return CosmicReport(matchCosmic(a,b,tolerance),errors.toList());
}
