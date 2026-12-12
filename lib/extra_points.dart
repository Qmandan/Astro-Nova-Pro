import 'dart:ffi' as f;
import 'package:ffi/ffi.dart';
import 'ephemeris.dart';
import 'analysis.dart';

typedef PathN = f.Void Function(f.Pointer<f.Char>);
typedef PathD = void Function(f.Pointer<f.Char>);
typedef StarN = f.Int32 Function(f.Pointer<f.Char>,f.Double,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef StarD = int Function(f.Pointer<f.Char>,double,int,f.Pointer<f.Double>,f.Pointer<f.Char>);
const extraBodies = <String,int>{'Ortalama Kuzey Ay Düğümü':10,'Ortalama Lilith':12,'Oskülatör Lilith':13,'Chiron':15,'Pholus':16,'Ceres':17,'Pallas':18,'Juno':19,'Vesta':20};
const fixedStars = ['Regulus','Spica','Aldebaran','Antares','Sirius','Algol','Fomalhaut','Vega','Betelgeuse','Arcturus'];
class ExtraResult {
 final Map<String,double> positions = {};
 final Map<String,String> errors = {};
}
/// Independent, typed A+B-C lot formula. Night reversal swaps B and C.
double evaluateLot(double a,double b,double c,{required bool day,bool reverseAtNight=true}){
 if(!a.isFinite||!b.isFinite||!c.isFinite){
  throw ArgumentError('Arap noktası bileşenleri sonlu olmalıdır.');
 }
 final result=norm(a)+(day||!reverseAtNight?norm(b)-norm(c):norm(c)-norm(b));
 return norm(result);
}
/// Available chart components for user-defined lots, in the chart's zodiac.
Map<String,double> lotComponents(ChartData chart){
 final result=<String,double>{
  for(final p in chart.planets) p.name:p.longitude,
  'ASC':chart.asc,'MC':chart.mc,
  'DSC':norm(chart.asc+180),'IC':norm(chart.mc+180),
  for(var i=0;i<chart.houses.length && i<12;i++) 'Ev ${i+1}':chart.houses[i],
 };
 if(result.containsKey('Kuzey Ay Düğümü')){
  result['Güney Ay Düğümü']=norm(result['Kuzey Ay Düğümü']!+180);
 }
 if(chart.vertex!=null)result['Vertex']=chart.vertex!;
 if(chart.antiVertex!=null)result['Anti-Vertex']=chart.antiVertex!;
 return Map.unmodifiable(result);
}
class LotFormula {
 final String a,b,c;
 final bool reverseAtNight;
 const LotFormula(this.a,this.b,this.c,{this.reverseAtNight=true});
 double calculate(ChartData chart,{bool? day}){
  final components=lotComponents(chart);
  double resolve(String key){
   final value=components[key];
   if(value==null||!value.isFinite)throw ArgumentError('Arap noktası bileşeni kullanılamıyor: $key');
   return value;
  }
  final daylight=day??chart.isDay;
  if(daylight==null&&reverseAtNight)throw StateError('Gündüz/gece bilgisi gerekli.');
  return evaluateLot(resolve(a),resolve(b),resolve(c),day:daylight??true,reverseAtNight:reverseAtNight);
 }
}
Map<String,double> arabicLots(ChartData chart,{required bool day}) {
 double p(String name)=>chart.planets.firstWhere((x)=>x.name==name).longitude;
 final sun=p('Güneş'),moon=p('Ay'),asc=chart.asc;
 return {'Güney Ay Düğümü':norm(p('Kuzey Ay Düğümü')+180),
 'Şans Noktası':evaluateLot(asc,moon,sun,day:day),
 'Ruh Noktası':evaluateLot(asc,sun,moon,day:day),
 };
}
ExtraResult calculateExtra(DateTime utc,String path,{EngineSettings? settings}) => withSwiss(EngineSettings(path:settings==null||settings.path.isEmpty?path:settings.path, mode:settings?.mode??EphemerisMode.swiss, ayanamsa:settings?.ayanamsa, jplFile:settings?.jplFile??"de431.eph"), () {
 final selected=settings??EngineSettings(mode:EphemerisMode.swiss,path:path);
 final dataPath=selected.path.isEmpty?path:selected.path;
 final zodiacFlag=selected.ayanamsa==null?0:65536;
 final requested=engineFlag(selected.mode);
 final result=ExtraResult(); final lib=Ephemeris().lib;
 final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
 final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
 final setPath=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final ptr=dataPath.toNativeUtf8(); final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
 try {
 setPath(ptr.cast<f.Char>());
 if(selected.mode==EphemerisMode.jpl){
  validateJplFile(dataPath,selected.jplFile);
  final j=selected.jplFile.toNativeUtf8();
  try{lib.lookupFunction<PathN,PathD>('swe_set_jpl_file')(j.cast<f.Char>());}finally{calloc.free(j);}
 }
 if(selected.ayanamsa!=null){
  lib.lookupFunction<f.Void Function(f.Int32,f.Double,f.Double),void Function(int,double,double)>('swe_set_sid_mode')(selected.ayanamsa!.nativeId,0,0);
 }
 for(final e in extraBodies.entries){
 err[0]=0;
 final flags=calc(jd,e.value,requested|256|zodiacFlag,xx,err);
 if(flags<0 || !engineMatches(flags,selected.mode)||!xx[0].isFinite){result.errors[e.key]='Seçilen efemeris motorunda hesaplama başarısız: ${err.cast<Utf8>().toDartString()}';}
 else {result.positions[e.key]=norm(xx[0]);}
 }
 try {
 final star=lib.lookupFunction<StarN,StarD>('swe_fixstar2_ut');
 for(final name in fixedStars){
 final buf=calloc<f.Char>(256);
 try {final src=name.toNativeUtf8();try{for(var i=0;i<name.length;i++){buf[i]=src.cast<f.Char>()[i];}}finally{calloc.free(src);}
 err[0]=0; final flags=star(buf,jd,requested|zodiacFlag,xx,err);
 if(flags<0 || !engineMatches(flags,selected.mode)||!xx[0].isFinite){result.errors[name]='Yıldız/efemeris dosyası gerekli veya hesaplama başarısız: ${err.cast<Utf8>().toDartString()}';}else{result.positions[name]=norm(xx[0]);}
 }finally{calloc.free(buf);}
 }
 }catch(e){for(final name in fixedStars){result.errors[name]='Sabit yıldız işlevi kullanılamıyor: $e';}}
 }finally{calloc.free(ptr);calloc.free(xx);calloc.free(err);}
 return result;
});
