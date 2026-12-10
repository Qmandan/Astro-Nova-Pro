import 'dart:math' as math;
import 'ephemeris.dart';
enum DirectionKey { ptolemy, naibod, cardan, custom }
// Static keys, degrees per tropical year. Cardan: 59 arcminutes/day symbolic.
double directionRate(DirectionKey key,{double customRate=1.0}) {
 final rate=switch(key){DirectionKey.ptolemy=>1.0,DirectionKey.naibod=>0.98564736,DirectionKey.cardan=>59/60,DirectionKey.custom=>customRate};
 if(!rate.isFinite||rate<=0||rate>10)throw ArgumentError('Geçersiz zaman anahtarı');
 return rate;
}
DateTime directionDate(DateTime birth,double years){
 if(!years.isFinite||years<0||years>10000)throw ArgumentError('Geçersiz yaş');
 return birth.toUtc().add(Duration(seconds:(years*365.2422*86400).round()));
}
double norm(double x)=>(x%360+360)%360;
double rightAscension(double longitude,double obliquity){final l=longitude*math.pi/180,e=obliquity*math.pi/180;return norm(math.atan2(math.sin(l)*math.cos(e),math.cos(l))*180/math.pi);}
class PrimaryHit {
 final String body,angle; final double arc,years; final bool converse;
 PrimaryHit(this.body,this.angle,this.arc,this.years,this.converse);
}
// Restricted zodiacal meridian directions, zero ecliptic latitude.
List<PrimaryHit> meridianDirections(ChartData chart,double obliquity,DirectionKey key,{double maxYears=100,bool converse=true,double customRate=1.0}){
 if(!obliquity.isFinite||obliquity<=0||obliquity>=90||!maxYears.isFinite||maxYears<0)throw ArgumentError('Geçersiz parametre');
 final rate=directionRate(key,customRate:customRate);
 final out=<PrimaryHit>[];
 for(final p in chart.planets){for(final offset in [0.0,180.0]){final target=rightAscension(chart.mc+offset,obliquity);final ra=rightAscension(p.longitude,obliquity);
 for(final reverse in [false,if(converse) true]){final arc=norm(reverse?target-ra:ra-target);final years=arc/rate;if(years<=maxYears)out.add(PrimaryHit(p.name,offset==0?'MC':'IC',arc,years,reverse));}}}
 out.sort((a,b)=>a.years.compareTo(b.years));return out;
}

class EquatorialPoint {
 final double ra, dec;
 const EquatorialPoint(this.ra,this.dec);
}
EquatorialPoint equatorialPoint(double lon,double lat,double eps){
 final l=lon*math.pi/180,b=lat*math.pi/180,e=eps*math.pi/180;
 final x=math.cos(b)*math.cos(l),y=math.cos(b)*math.sin(l)*math.cos(e)-math.sin(b)*math.sin(e),z=math.cos(b)*math.sin(l)*math.sin(e)+math.sin(b)*math.cos(e);
 return EquatorialPoint(norm(math.atan2(y,x)*180/math.pi),math.asin(z.clamp(-1.0,1.0))*180/math.pi);
}
// Local sidereal angle at horizon crossing. Null for circumpolar/tangent points.
double? horizonSidereal(EquatorialPoint p,double latitude,bool rising){
 final q=-math.tan(latitude*math.pi/180)*math.tan(p.dec*math.pi/180);
 if(!q.isFinite||q.abs()>=1)return null;
 final h=math.acos(q)*180/math.pi;
 return norm(p.ra+(rising?-h:h));
}
class AngularDirectionResult {
 final List<PrimaryHit> hits; final List<String> skipped;
 AngularDirectionResult(this.hits,this.skipped);
}
// Rotation of the natal meridian to an angular crossing, with optional latitude.
// Zodiacal aspect points are projected onto the ecliptic, not mundane aspects.
AngularDirectionResult angularDirections(ChartData chart,double eps,double latitude,DirectionKey key,{double maxYears=100,bool converse=true,bool useLatitude=false,double customRate=1.0,List<int> aspects=const [0,60,90,120,180]}){
 if(!latitude.isFinite||latitude.abs()>=90||!eps.isFinite||eps<=0||eps>=90||!maxYears.isFinite||maxYears<0)throw ArgumentError('Geçersiz parametre');
 final ramc=rightAscension(chart.mc,eps),rate=directionRate(key,customRate:customRate);
 final hits=<PrimaryHit>[],skipped=<String>[];
 for(final p in chart.planets){
  if(useLatitude&&p.latitude==null){skipped.add('${p.name}: enlem yok');continue;}
  for(final a in aspects.toSet()){
   if(a<0||a>180)throw ArgumentError('Geçersiz açı');
   for(final offset in [a,if(a!=0&&a!=180) -a]){
    final eq=equatorialPoint(p.longitude+offset,useLatitude&&a==0?p.latitude!:0,eps);
    final targets=<String,double?>{'MC':eq.ra,'IC':norm(eq.ra+180),'ASC':horizonSidereal(eq,latitude,true),'DSC':horizonSidereal(eq,latitude,false)};
    for(final entry in targets.entries){
     final target=entry.value,label='${entry.key} (${offset}°)';
     if(target==null){skipped.add('${p.name} → $label: ufuk kesişimi yok');continue;}
     for(final reverse in [false,if(converse) true]){
      final arc=norm(reverse?ramc-target:target-ramc),years=arc/rate;
      if(years<=maxYears)hits.add(PrimaryHit(p.name,label,arc,years,reverse));
     }
    }
   }
  }
 }
 hits.sort((a,b)=>a.years.compareTo(b.years));return AngularDirectionResult(hits,skipped);
}

// Experimental proportional semi-arc conjunctions: rotate promissor to
// the natal significator's fractional diurnal/nocturnal semi-arc position.
// Circumpolar and tangent bodies are excluded rather than approximated.
double? semiArc(double dec,double latitude){
 final q=-math.tan(latitude*math.pi/180)*math.tan(dec*math.pi/180);
 if(!q.isFinite||q.abs()>=1)return null;
 return math.acos(q)*180/math.pi;
}
double? proportionalHourAngle(double natalHour,double sourceSemi,double targetSemi){
 if(sourceSemi<=0||sourceSemi>=180||targetSemi<=0||targetSemi>=180)return null;
 final h=norm(natalHour+180)-180, a=h.abs();
 final mapped=a<=sourceSemi?a/sourceSemi*targetSemi:180-(180-a)/(180-sourceSemi)*(180-targetSemi);
 return h<0?-mapped:mapped;
}
AngularDirectionResult mundaneConjunctions(ChartData chart,double eps,double latitude,DirectionKey key,{double maxYears=100,bool converse=true,double customRate=1.0,List<int> aspects=const [0],MundaneMethod method=MundaneMethod.semiArc}){
 if(!latitude.isFinite||latitude.abs()>=90||!eps.isFinite||eps<=0||eps>=90||!maxYears.isFinite||maxYears<0)throw ArgumentError('Geçersiz parametre');
 final ramc=rightAscension(chart.mc,eps),rate=directionRate(key,customRate:customRate);
 final points=<String,EquatorialPoint>{}, arcs=<String,double>{}, skipped=<String>[],hits=<PrimaryHit>[];
 for(final p in chart.planets){if(p.latitude==null){skipped.add('${p.name}: enlem yok');continue;} final eq=equatorialPoint(p.longitude,p.latitude!,eps),sa=semiArc(eq.dec,latitude);if(sa==null&&method==MundaneMethod.semiArc){skipped.add('${p.name}: yarı yay tanımsız');continue;}points[p.name]=eq;if(sa!=null)arcs[p.name]=sa;}
 for(final s in points.entries){for(final p in points.entries){if(s.key==p.key)continue;
 final phase=method==MundaneMethod.semiArc?mundanePhase(ramc-s.value.ra,arcs[s.key]!):circlePhase(ramc-s.value.ra,s.value.dec,latitude,method);
 if(phase==null){skipped.add('${s.key}: izdüşüm tanımsız');continue;}
 for(final a in aspects.toSet()){
 if(a<0||a>180)throw ArgumentError('Geçersiz açı');
 for(final offset in [a,if(a!=0&&a!=180) -a]){
 final hours=method==MundaneMethod.semiArc?[mundaneHour(phase+offset,arcs[p.key]!)]:circleHours(phase+offset,p.value.dec,latitude,method);
 for(final h in hours){
 final target=norm(p.value.ra+h);
 for(final reverse in [false,if(converse) true]){final arc=norm(reverse?ramc-target:target-ramc),years=arc/rate;if(years<=maxYears)hits.add(PrimaryHit(p.key,'${s.key} • mundane ${offset}°',arc,years,reverse));}
 }}}}}
 hits.sort((a,b)=>a.years.compareTo(b.years));return AngularDirectionResult(hits,skipped);
}

// Mundane phase: upper culmination 0, setting 90, lower 180, rising 270.
double mundanePhase(double hour,double semi){
 if(!hour.isFinite||!semi.isFinite||semi<=0||semi>=180)throw ArgumentError('Geçersiz yarı yay');
 return norm(proportionalHourAngle(hour,semi,90)!);
}
double mundaneHour(double phase,double semi){
 if(!phase.isFinite||!semi.isFinite||semi<=0||semi>=180)throw ArgumentError('Geçersiz yarı yay');
 return proportionalHourAngle(phase,90,semi)!;
}

// Experimental house-circle projections, not certified classical directions.
enum MundaneMethod { semiArc, regiomontanus, campanus, morinus }
// Equatorial hour angle H positive westward. Project along circles through
// north/south horizon points. Campanus uses prime vertical, Regio equator.
double? circlePhase(double hour,double dec,double latitude,MundaneMethod method){
 final h=hour*math.pi/180,d=dec*math.pi/180,f=latitude*math.pi/180;
 final w=math.cos(d)*math.sin(h),u=math.sin(f)*math.sin(d)+math.cos(f)*math.cos(d)*math.cos(h);
 if(method==MundaneMethod.morinus)return math.cos(d).abs()<1e-12?null:norm(hour);
 final x=method==MundaneMethod.campanus?u:u/math.cos(f);
 if(math.sqrt(x*x+w*w)<1e-12)return null;
 return norm(math.atan2(w,x)*180/math.pi);
}
List<double> circleHours(double phase,double dec,double latitude,MundaneMethod method){
 if(method==MundaneMethod.morinus)return math.cos(dec*math.pi/180).abs()<1e-12?[]:[norm(phase)];
 final p=phase*math.pi/180,d=dec*math.pi/180,f=latitude*math.pi/180;
 final scale=method==MundaneMethod.campanus?1.0:1/math.cos(f);
 final a=math.cos(d)*math.cos(p),b=-scale*math.cos(f)*math.cos(d)*math.sin(p),c=scale*math.sin(f)*math.sin(d)*math.sin(p);
 final r=math.sqrt(a*a+b*b);if(r<1e-12||c.abs()>r)return [];
 final shift=math.atan2(b,a),q=math.asin((c/r).clamp(-1.0,1.0));
 final out=<double>[];
 for(final h in [q-shift,math.pi-q-shift]){final deg=norm(h*180/math.pi),v=circlePhase(deg,dec,latitude,method);if(v!=null&&(norm(v-phase+180)-180).abs()<1e-6&&!out.any((x)=>(norm(x-deg+180)-180).abs()<1e-6))out.add(deg);}
 return out;
}
