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
Map<String,double> arabicLots(ChartData chart,{required bool day}) {
 double p(String name)=>chart.planets.firstWhere((x)=>x.name==name).longitude;
 final sun=p('Güneş'),moon=p('Ay'),asc=chart.asc;
 return {'Güney Ay Düğümü':norm(p('Kuzey Ay Düğümü')+180),
 'Şans Noktası':norm(asc+(day?moon-sun:sun-moon)),
 'Ruh Noktası':norm(asc+(day?sun-moon:moon-sun)),
 };
}
ExtraResult calculateExtra(DateTime utc,String path) {
 final result=ExtraResult(); final lib=Ephemeris().lib;
 final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
 final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
 final setPath=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final ptr=path.toNativeUtf8(); final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
 try {
 setPath(ptr.cast<f.Char>());
 for(final e in extraBodies.entries){
 err[0]=0;
 final flags=calc(jd,e.value,2|256,xx,err);
 if(flags<0 || (flags&2)==0){result.errors[e.key]='Swiss Ephemeris dosyası gerekli veya hesaplama başarısız: ${err.cast<Utf8>().toDartString()}';}
 else {result.positions[e.key]=norm(xx[0]);}
 }
 try {
 final star=lib.lookupFunction<StarN,StarD>('swe_fixstar2_ut');
 for(final name in fixedStars){
 final buf=calloc<f.Char>(256);
 try {final src=name.toNativeUtf8();try{for(var i=0;i<name.length;i++){buf[i]=src.cast<f.Char>()[i];}}finally{calloc.free(src);}
 err[0]=0; final flags=star(buf,jd,2,xx,err);
 if(flags<0 || (flags&2)==0){result.errors[name]='Yıldız/efemeris dosyası gerekli veya hesaplama başarısız: ${err.cast<Utf8>().toDartString()}';}else{result.positions[name]=norm(xx[0]);}
 }finally{calloc.free(buf);}
 }
 }catch(e){for(final name in fixedStars){result.errors[name]='Sabit yıldız işlevi kullanılamıyor: $e';}}
 }finally{calloc.free(ptr);calloc.free(xx);calloc.free(err);}
 return result;
}
