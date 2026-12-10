import 'custom_bounds.dart';
import 'analysis.dart';
import 'classical.dart';
import 'pro_analysis.dart';
import 'ephemeris.dart';
import 'star_events.dart';
import 'catalog.dart';
Map<String,int> almutenScores(Iterable<double> points,{required bool day,bool pt=false,BoundProfile? boundProfile,CustomBounds? customBounds,BoundSignBoundary boundary=BoundSignBoundary.zeroBased,TriplicityProfile profile=TriplicityProfile.dorotheus}) {final out={for(final n in classicalNames)n:0};for(final p in points){for(final e in essentialScores(p,day:day,usePtolemy:pt,boundProfile:boundProfile,customBounds:customBounds,boundary:boundary,profile:profile).entries){out[e.key]=out[e.key]!+e.value;}}return out;}
String winners(Map<String,int> scores){final max=scores.values.reduce((a,b)=>a>b?a:b);return scores.entries.where((e)=>e.value==max).map((e)=>'${e.key} ($max)').join(' / ');}
int debility(Planet p){final s=(signOf(p.longitude)+6)%12;return (rulers[s]==p.name?-5:0)+(exaltations[s]==p.name?-4:0);}
int houseScore(int h)=>const [5,3,1,4,3,1,4,2,2,5,4,1][h-1];
double fortune(double asc,double sun,double moon,bool day)=>norm(asc+(day?moon-sun:sun-moon));
class PlanetHour {final String ruler;final int index;final bool day;final DateTime start,end;const PlanetHour(this.ruler,this.index,this.day,this.start,this.end);}
PlanetHour planetaryHour(DateTime birth,DateTime rise,DateTime set,DateTime nextRise,int weekday){if(!rise.isBefore(set)||!set.isBefore(nextRise)||birth.isBefore(rise)||!birth.isBefore(nextRise)||weekday<1||weekday>7)throw ArgumentError('Gezegen saati aralığı geçersiz');final day=birth.isBefore(set);final a=day?rise:set,b=day?set:nextRise;final span=b.difference(a).inMicroseconds;final i=birth.difference(a).inMicroseconds*12~/span;final order=[6,5,4,0,3,2,1];final first=[1,4,2,5,3,6,0][weekday-1];final index=i+(day?0:12);return PlanetHour(classicalNames[order[(order.indexOf(first)+index)%7]],index+1,day,a.add(Duration(microseconds:(span*i/12).ceil())),a.add(Duration(microseconds:(span*(i+1)/12).ceil())));}
PlanetHour calculatePlanetHour(DateTime birth,ChartData chart,double lat,double lon,{bool geometric=true,int? offsetMinutes}){
 final offset=Duration(minutes:offsetMinutes??(lon*4).round());
 final local=birth.toUtc().add(offset);
 final midnight=DateTime.utc(local.year,local.month,local.day).subtract(offset);
 final rises=<DateTime>[],sets=<DateTime>[];
 for(var i=-2;i<=2;i++){
  final e=starEvents(const CatalogEntry('Güneş',''),midnight.add(Duration(days:i)),chart.settings.path,lat,lon,bodyId:0,refraction:!geometric,discCenter:geometric,settings:chart.settings);
  for(final pair in [(e[0],rises),(e[1],sets)]){final t=pair.$1.utc;if(t!=null&&!pair.$2.contains(t))pair.$2.add(t);}
 }
 rises.sort();sets.sort();
 final before=rises.where((x)=>!x.isAfter(birth)).toList(),after=rises.where((x)=>x.isAfter(birth)).toList();
 if(before.isEmpty||after.isEmpty)throw StateError('Gezegen saati tanımsız: yakın günlerde Güneş doğuşu yok veya efemeris hatası.');
 final rise=before.last,next=after.first;
 final between=sets.where((x)=>x.isAfter(rise)&&x.isBefore(next)).toList();
 if(between.length!=1||next.difference(rise)>const Duration(hours:36))throw StateError('Gezegen saati tanımsız: düzenli doğuş/batış döngüsü yok.');
 return planetaryHour(birth,rise,between.single,next,rise.add(offset).weekday);
}
String planetaryDayRuler(PlanetHour h){const order=['Satürn','Jüpiter','Mars','Güneş','Venüs','Merkür','Ay'];return order[(order.indexOf(h.ruler)-(h.index-1))%7];}
