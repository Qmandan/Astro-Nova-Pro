import 'dart:math' as m;
import 'dart:ffi' as f;
import 'package:ffi/ffi.dart';
import 'ephemeris.dart';
import 'catalog_engine.dart';
import 'extra_points.dart';
import 'analysis.dart';
class Equatorial {
 final String name; final double ra,dec;
 const Equatorial(this.name,this.ra,this.dec);
}
class AngularEvent {
 final String angle; final double lst;
 const AngularEvent(this.angle,this.lst);
}
List<AngularEvent> angularEvents(Equatorial p,double latitude){
 final r=m.pi/180, x=-m.tan(latitude*r)*m.tan(p.dec*r);
 return [AngularEvent('MC',norm(p.ra)),AngularEvent('IC',norm(p.ra+180)),if(x.abs()<1)...[AngularEvent('ASC',norm(p.ra-m.acos(x)/r)),AngularEvent('DSC',norm(p.ra+m.acos(x)/r))]];
}
double siderealMinutes(double a,double b)=>separation(a,b)*4;
Map<String,double> declinationAspects(double a,double b,double orb)=>{
 if((a-b).abs()<=orb) 'Paralel':(a-b).abs(),
 if((a+b).abs()<=orb) 'Kontraparalel':(a+b).abs(),
};
List<Equatorial> natalEquatorial(DateTime utc)=> withSwiss(const EngineSettings(), () {
 final lib=Ephemeris().lib,calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
 final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
 try{final out=<Equatorial>[];const names=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn','Uranüs','Neptün','Plüton','Kuzey Ay Düğümü'];
 for(var i=0;i<names.length;i++){final ret=calc(2440587.5+utc.millisecondsSinceEpoch/86400000.0,i==10?11:i,4|2048,xx,err);if(ret<0||(ret&4)==0)throw StateError(err.cast<Utf8>().toDartString());out.add(Equatorial(names[i],xx[0],xx[1]));}return out;
 }finally{calloc.free(xx);calloc.free(err);}
});
typedef MagN=f.Int32 Function(f.Pointer<f.Char>,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef MagD=int Function(f.Pointer<f.Char>,f.Pointer<f.Double>,f.Pointer<f.Char>);
double starMagnitude(CatalogPosition p,String path)=> withSwiss(EngineSettings(path:path, mode:EphemerisMode.swiss), () {
 final lib=Ephemeris().lib,fn=lib.lookupFunction<MagN,MagD>('swe_fixstar2_mag');
 final setPath=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final dir=path.toNativeUtf8(),src=p.entry.query.toNativeUtf8(),buf=calloc<f.Char>(256),err=calloc<f.Char>(256),mag=calloc<f.Double>();
 try{if(src.length>=256)throw FormatException('Yıldız adı çok uzun');setPath(dir.cast<f.Char>());for(var i=0;i<=src.length;i++){buf[i]=src.cast<f.Char>()[i];}if(fn(buf,mag,err)<0)throw StateError(err.cast<Utf8>().toDartString());return mag.value;}finally{calloc.free(dir);calloc.free(src);calloc.free(buf);calloc.free(err);calloc.free(mag);}
});
