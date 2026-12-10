import 'ephemeris.dart';

double wrap(double x)=>(x%360+360)%360;
double signed(double x)=>wrap(x+180)-180;
DateTime shift(DateTime t,double days)=>t.add(Duration(microseconds:(days*86400000000).round()));
class Predictive {
 final Ephemeris engine; final double lat,lon; final String system;
 final EngineSettings settings;
 Predictive(this.engine,this.lat,this.lon,this.system,{this.settings=const EngineSettings()});
 ChartData at(DateTime t)=>settings.calculate(engine,t,lat,lon,system);
 DateTime progressedTime(DateTime birth,DateTime target)=>shift(birth,target.difference(birth).inMicroseconds/86400000000/365.2422);
 ChartData progressed(DateTime birth,DateTime target)=>at(progressedTime(birth,target));
 ChartData solarArc(DateTime birth,DateTime target){final n=at(birth),p=progressed(birth,target);final arc=wrap(p.planets.first.longitude-n.planets.first.longitude);return ChartData([for(final x in n.planets)Planet(x.name,wrap(x.longitude+arc),0)],n.houses.map((x)=>wrap(x+arc)).toList(),wrap(n.asc+arc),wrap(n.mc+arc),settings:settings);}
 // First direct crossing at or after start. Solar and lunar longitude are direct.
 DateTime nextReturn(DateTime birth,DateTime start,int body){final goal=at(birth).planets[body].longitude;double delta(DateTime t)=>signed(at(t).planets[body].longitude-goal);final step=body==0?1.0:0.25;final limit=body==0?370.0:30.0;var a=start;var fa=delta(a);if(fa.abs()<1e-8)return a;for(double d=step;d<=limit;d+=step){var b=shift(start,d);final fb=delta(b);if(fa<=0&&fb>=0&&fb-fa<180){for(var i=0;i<40&&b.difference(a).inMilliseconds>100;i++){final m=a.add(Duration(microseconds:b.difference(a).inMicroseconds~/2));if(delta(m)>=0){b=m;}else{a=m;}}return b;}a=b;fa=fb;}throw StateError('Dönüş bulunamadı.');}
}
