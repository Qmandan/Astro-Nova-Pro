import 'ephemeris.dart';
double norm(double x)=> (x%360+360)%360;
double separation(double a,double b){final d=norm(a-b);return d>180?360-d:d;}
int houseOf(double longitude,List<double> cusps){for(var i=0;i<12;i++){if(norm(longitude-cusps[i])<norm(cusps[(i+1)%12]-cusps[i]))return i+1;}throw StateError('Ev sınırları geçersiz');}
class Aspect {final Planet a,b;final int angle;final double orb;final String phase;Aspect(this.a,this.b,this.angle,this.orb,this.phase);}
List<Aspect> aspects(List<Planet> planets,Map<int,double> orbs){final out=<Aspect>[];for(var i=0;i<planets.length;i++){for(var j=i+1;j<planets.length;j++){final a=planets[i],b=planets[j];final d=separation(a.longitude,b.longitude);for(final e in orbs.entries){final orb=(d-e.key).abs();if(orb<=e.value){final next=(separation(a.longitude+a.speed/1440,b.longitude+b.speed/1440)-e.key).abs();out.add(Aspect(a,b,e.key,orb,orb<1e-7?'Kesin':(next-orb).abs()<1e-9?'Durağan':next<orb?'Yaklaşan':'Uzaklaşan'));}}}}return out;}
const signs=['Koç','Boğa','İkizler','Yengeç','Aslan','Başak','Terazi','Akrep','Yay','Oğlak','Kova','Balık'];
String degree(double x){final n=(norm(x)*3600).floor();return '${signs[n~/108000]} ${(n%108000)~/3600}° ${(n%3600)~/60}′ ${n%60}″';}
