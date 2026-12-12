import 'dart:ffi' as f;
import 'package:ffi/ffi.dart';
import 'catalog.dart';
import 'ephemeris.dart';
import 'extra_points.dart';
import 'analysis.dart';

class StarMotion {
 final double j2000Ra,j2000Dec,dateRa,dateDec;
 const StarMotion(this.j2000Ra,this.j2000Dec,this.dateRa,this.dateDec);
}
// Geometric astrometric direction, without annual aberration, deflection or nutation.
StarMotion starMotion(CatalogEntry entry,DateTime utc,String path)=> withSwiss(EngineSettings(path:path, mode:EphemerisMode.swiss), () {
 if(entry.number!=null)throw ArgumentError('Sabit yıldız gerekli');
 final lib=Ephemeris().lib;
 final star=lib.lookupFunction<StarN,StarD>('swe_fixstar2_ut');
 final set=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final dir=path.toNativeUtf8(),name=entry.query.toNativeUtf8(),buf=calloc<f.Char>(256),err=calloc<f.Char>(256),out=calloc<f.Double>(6);
 try{
 if(name.length>=256)throw ArgumentError('Yıldız adı çok uzun');
 set(dir.cast<f.Char>());
 final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
 List<double> run(int flags){for(var i=0;i<=name.length;i++){buf[i]=name.cast<f.Char>()[i];}err[0]=0;
 final ret=star(buf,jd,flags,out,err);
 if(ret<0||!out[0].isFinite||!out[1].isFinite)throw StateError(err.cast<Utf8>().toDartString());
 return [norm(out[0]),out[1]];}
 const base=2|2048|16|64|512|1024;
 final fixed=run(base|32),date=run(base);
 return StarMotion(fixed[0],fixed[1],date[0],date[1]);
 }finally{for(final p in [dir,name,buf,err,out]){calloc.free(p);}}
});
double signedDelta(double a,double b)=>norm(b-a+180)-180;
class MotionComparison {
 final StarMotion first,last;
 const MotionComparison(this.first,this.last);
 double get fixedRaChange=>signedDelta(first.j2000Ra,last.j2000Ra);
 double get fixedDecChange=>last.j2000Dec-first.j2000Dec;
 double get frameRaChange=>signedDelta(signedDelta(first.j2000Ra,first.dateRa),signedDelta(last.j2000Ra,last.dateRa));
 double get frameDecChange=>(last.dateDec-last.j2000Dec)-(first.dateDec-first.j2000Dec);
}
MotionComparison compareMotion(CatalogEntry e,DateTime a,DateTime b,String path)=>MotionComparison(starMotion(e,a,path),starMotion(e,b,path));
