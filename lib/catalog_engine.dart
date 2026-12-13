import 'dart:ffi' as f;
import 'package:ffi/ffi.dart';
import 'catalog.dart';
import 'ephemeris.dart';
import 'extra_points.dart';
import 'analysis.dart';
class CatalogPosition {
 final CatalogEntry entry; final double longitude,latitude,speed,declination,ra;
 final String backend;
 CatalogPosition(this.entry,this.longitude,this.latitude,this.speed,this.declination,this.ra,this.backend);
}
class CatalogReport {final positions=<CatalogPosition>[];final errors=<String,String>{};}
CatalogReport calculateCatalog(DateTime utc,String path,List<CatalogEntry> entries,{Ayanamsa? ayanamsa})=> withSwiss(EngineSettings(path:path, mode:EphemerisMode.swiss, ayanamsa:ayanamsa), () {
 final report=CatalogReport(),lib=Ephemeris().lib;
 final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
 final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
 final star=lib.lookupFunction<StarN,StarD>('swe_fixstar2_ut');
 final setPath=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final p=path.toNativeUtf8(),xx=calloc<f.Double>(6),err=calloc<f.Char>(256),buf=calloc<f.Char>(256);
 try{setPath(p.cast<f.Char>());
 if(ayanamsa!=null)lib.lookupFunction<f.Void Function(f.Int32,f.Double,f.Double),void Function(int,double,double)>('swe_set_sid_mode')(ayanamsa.nativeId,0,0);
 final zodiacFlag=ayanamsa==null?0:65536;
 for(final e in entries){try{
 int run(int flags){err[0]=0;if(e.number!=null)return calc(jd,swissId(e.number!),flags,xx,err);
 final src=e.query.toNativeUtf8();try{if(src.length>=256)throw FormatException('Yıldız adı çok uzun');for(var i=0;i<=src.length;i++){buf[i]=src.cast<f.Char>()[i];}}finally{calloc.free(src);}return star(buf,jd,flags,xx,err);}
 final flags=run(2|256|zodiacFlag);if(flags<0||(e.number!=null&&(flags&2)==0))throw StateError('Efemeris eksik veya hesaplama başarısız: ${err.cast<Utf8>().toDartString()}');
 final lon=norm(xx[0]),lat=xx[1],speed=xx[3];final eq=run(2|256|2048);if(eq<0||(e.number!=null&&(eq&2)==0))throw StateError('Ekvator koordinatları hesaplanamadı');
 if(![lon,lat,speed,xx[0],xx[1]].every((v)=>v.isFinite)||lat.abs()>90||xx[1].abs()>90)throw StateError('Geçersiz koordinat');
 report.positions.add(CatalogPosition(e,lon,lat,speed,xx[1],norm(xx[0]),(flags&2)!=0?'Swiss':(flags&4)!=0?'Moshier':(flags&1)!=0?'JPL':'Belirtilmedi'));
 }catch(err){report.errors[e.key]='${e.name}: $err';}}}finally{calloc.free(p);calloc.free(xx);calloc.free(err);calloc.free(buf);}return report;
});
