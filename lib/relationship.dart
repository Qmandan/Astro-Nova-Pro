import 'ephemeris.dart';
import 'analysis.dart';
import 'dart:math' as math;

double midpoint(double a,double b){final d=norm(b-a+180)-180;if((d.abs()-180).abs()<1e-9)throw StateError('180° karşıt noktada orta nokta belirsiz.');return norm(a+d/2);}
ChartData composite(ChartData a,ChartData b){if(a.settings.nodeMode!=b.settings.nodeMode||a.settings.mode!=b.settings.mode||a.settings.path!=b.settings.path||a.settings.jplFile!=b.settings.jplFile)throw ArgumentError('Kompozit motor ayarları farklı.');if(a.planets.length!=b.planets.length)throw ArgumentError('Nokta listeleri farklı.');return ChartData([for(var i=0;i<a.planets.length;i++)Planet(a.planets[i].name,midpoint(a.planets[i].longitude,b.planets[i].longitude),0)],List.generate(12,(i)=>midpoint(a.houses[i],b.houses[i])),midpoint(a.asc,b.asc),midpoint(a.mc,b.mc),settings:a.settings);}
DateTime davisonTime(DateTime a,DateTime b)=>a.toUtc().add(Duration(microseconds:b.difference(a).inMicroseconds~/2));
List<double> geographicMidpoint(double lat1,double lon1,double lat2,double lon2){const k=math.pi/180;final a=lat1*k,b=lat2*k,c=lon1*k,d=lon2*k;final x=math.cos(a)*math.cos(c)+math.cos(b)*math.cos(d),y=math.cos(a)*math.sin(c)+math.cos(b)*math.sin(d),z=math.sin(a)+math.sin(b);if(math.sqrt(x*x+y*y+z*z)<1e-10)throw StateError('Antipodal konumlar.');return [math.atan2(z,math.sqrt(x*x+y*y))/k,math.atan2(y,x)/k];}
ChartData draconic(ChartData a){final n=a.planets.firstWhere((p)=>p.name=='Kuzey Ay Düğümü');return ChartData([for(final p in a.planets)Planet(p.name,norm(p.longitude-n.longitude),p.speed-n.speed)],a.houses.map((x)=>norm(x-n.longitude)).toList(),norm(a.asc-n.longitude),norm(a.mc-n.longitude),settings:a.settings);}
List<Planet> harmonic(ChartData a,int n){if(n<1||n>360)throw ArgumentError('Harmonik 1–360 olmalı.');return [for(final p in a.planets)Planet(p.name,norm(p.longitude*n),p.speed*n)];}
