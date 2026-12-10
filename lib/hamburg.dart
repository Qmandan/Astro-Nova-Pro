import 'dart:ffi' as f;
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'ephemeris.dart';
import 'midpoints.dart';
const hamburgNames=['Cupido','Hades','Zeus','Kronos','Apollon','Admetos','Vulkanus','Poseidon'];
class HamburgResult {
 final List<Planet> points; final Map<String,String> errors;
 HamburgResult(this.points,this.errors);
}
HamburgResult hamburgPoints(DateTime utc,String path){
 if(!File('$path/seorbel.txt').existsSync()) throw StateError('seorbel.txt gerekli; varsayılan yörüngeye sessiz geçiş engellendi.');
 final lib=Ephemeris().lib;
 final p=path.toNativeUtf8(); final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
 try{
 lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_ephe_path')(p.cast<f.Char>());
 final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
 final points=<Planet>[],errors=<String,String>{};
 final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
 for(var i=0;i<8;i++){
 err[0]=0; final r=calc(jd,40+i,4|256,xx,err);
 if(!engineMatches(r,EphemerisMode.moshier)||!xx[0].isFinite||!xx[3].isFinite){errors[hamburgNames[i]]=err.cast<Utf8>().toDartString();continue;}
 points.add(Planet(hamburgNames[i],xx[0],xx[3]));
 }return HamburgResult(points,errors);
 }finally{calloc.free(p);calloc.free(xx);calloc.free(err);}
}
class PlanetPicture {final Planet a,b,c;final double longitude;PlanetPicture(this.a,this.b,this.c):longitude=normalize(a.longitude+b.longitude-c.longitude,360);}
List<PlanetPicture> planetPictures(List<Planet> points){
 final result=<PlanetPicture>[];
 for(var i=0;i<points.length;i++){for(var j=i+1;j<points.length;j++){for(var k=0;k<points.length;k++){if(k!=i&&k!=j)result.add(PlanetPicture(points[i],points[j],points[k]));}}}return result;
}
