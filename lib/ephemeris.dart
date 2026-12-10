import 'dart:ffi' as f;
import 'dart:io';
import 'package:ffi/ffi.dart';
enum EphemerisMode { swiss, moshier, jpl }
enum LunarNodeMode { trueNode, meanNode }
int lunarNodeId(LunarNodeMode mode)=>mode==LunarNodeMode.trueNode?11:10;
int engineFlag(EphemerisMode mode) => switch(mode) {EphemerisMode.swiss=>2, EphemerisMode.moshier=>4, EphemerisMode.jpl=>1};
bool engineMatches(int result, EphemerisMode mode) => result>=0 && (result&7)==engineFlag(mode);
void validateJplFile(String path,String name){
 if(!RegExp(r'^de[0-9]+\.eph
 final EphemerisMode mode;
 final LunarNodeMode nodeMode;
 final String path, jplFile;
 const EngineSettings({this.mode=EphemerisMode.moshier,this.nodeMode=LunarNodeMode.trueNode,this.path='',this.jplFile='de431.eph'});
 ChartData calculate(Ephemeris engine,DateTime utc,double lat,double lon,String system)=>engine.calculate(utc,lat,lon,system,mode:mode,path:path,jplFile:jplFile,nodeMode:nodeMode);
}
class Planet {
 final String name; final double longitude, speed; final double? latitude;
 Planet(this.name,this.longitude,this.speed,{this.latitude});
}
Planet southLunarNode(Planet north) {
 if(north.name!='Kuzey Ay Düğümü'||!north.longitude.isFinite||!north.speed.isFinite)throw ArgumentError('Geçersiz Kuzey Ay Düğümü');
 return Planet('Güney Ay Düğümü',(north.longitude+180)%360,north.speed,latitude:north.latitude==null?null:-north.latitude!);
}
class ChartData {
 Planet get southNode=>southLunarNode(planets.firstWhere((p)=>p.name=='Kuzey Ay Düğümü'));
 final List<Planet> planets; final List<double> houses; final double asc,mc;
 final EngineSettings settings;
 ChartData(this.planets,this.houses,this.asc,this.mc,{this.settings=const EngineSettings()});
}
typedef CalcN = f.Int32 Function(f.Double,f.Int32,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef CalcD = int Function(double,int,int,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef HouseN = f.Int32 Function(f.Double,f.Double,f.Double,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Double>);
typedef HouseD = int Function(double,double,double,int,f.Pointer<f.Double>,f.Pointer<f.Double>);
class Ephemeris {
 final f.DynamicLibrary lib;
 Ephemeris():lib=_open();
 static f.DynamicLibrary _open(){
  try {return Platform.isIOS?f.DynamicLibrary.process():_openAndroid();}
  catch(e){throw StateError('Swiss Ephemeris native kütüphanesi yüklenemedi: $e');}
 }
 static f.DynamicLibrary _openAndroid(){
  try {return f.DynamicLibrary.open('libsweph.so');}
  catch (_) {return f.DynamicLibrary.open('libswe.so');}
 }
 String version(){
  final buffer=calloc<f.Char>(256);
  try {final fn=lib.lookupFunction<f.Pointer<f.Char> Function(f.Pointer<f.Char>),f.Pointer<f.Char> Function(f.Pointer<f.Char>)>('swe_version');
   fn(buffer);return buffer.cast<Utf8>().toDartString();
  } finally {calloc.free(buffer);}
 }
 void checkSymbols(){
  for(final name in ['swe_version','swe_calc_ut','swe_houses','swe_fixstar2_ut','swe_fixstar2_mag','swe_rise_trans','swe_heliacal_ut','swe_set_ephe_path','swe_set_jpl_file','swe_azalt']){
   if(!lib.providesSymbol(name))throw StateError('Eksik native fonksiyon: $name');
  }
 }
 double solarRa(DateTime utc,EngineSettings settings){
  final mode=settings.mode,path=settings.path,jplFile=settings.jplFile;
  final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
  try {
   if(mode!=EphemerisMode.moshier){
    if(path.isEmpty || !Directory(path).existsSync()) throw StateError('Efemeris klasörü bulunamadı');
    final p=path.toNativeUtf8();
    try {lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_ephe_path')(p.cast<f.Char>());} finally {calloc.free(p);}
    if(mode==EphemerisMode.jpl){
     validateJplFile(path,jplFile);
     final j=jplFile.toNativeUtf8();try{lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_jpl_file')(j.cast<f.Char>());}finally{calloc.free(j);}
    }
   }
   final result=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut')(2440587.5+utc.millisecondsSinceEpoch/86400000.0,0,engineFlag(mode)|2048,xx,err);
   if(!engineMatches(result,mode)||!xx[0].isFinite)throw StateError('Güneş RA hesaplanamadı: ${err.cast<Utf8>().toDartString()}');
   return xx[0];
  } finally {calloc.free(xx);calloc.free(err);}
 }
 bool moonAboveHorizon(DateTime utc,EngineSettings settings,double lat,double lon,{DateTime? orientationUtc}){
  final moon=settings.calculate(this,utc,lat,lon,'W').planets[1];
  final geo=calloc<f.Double>(3),input=calloc<f.Double>(3),output=calloc<f.Double>(3);
  try{geo[0]=lon;geo[1]=lat;input[0]=moon.longitude;input[1]=moon.latitude!;input[2]=1;
   final fn=lib.lookupFunction<f.Void Function(f.Double,f.Int32,f.Pointer<f.Double>,f.Double,f.Double,f.Pointer<f.Double>,f.Pointer<f.Double>),void Function(double,int,f.Pointer<f.Double>,double,double,f.Pointer<f.Double>,f.Pointer<f.Double>)>('swe_azalt');
   // Keep the event's equatorial coordinates, but use the requested horizon epoch.
   final eventJd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
   final eq=calloc<f.Double>(6),err=calloc<f.Char>(256);
   try{final flag=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut')(eventJd,1,engineFlag(settings.mode)|2048,eq,err);
    if(!engineMatches(flag,settings.mode))throw StateError('Ay ekvator koordinatı hesaplanamadı');
    input[0]=eq[0];input[1]=eq[1];
    fn(2440587.5+(orientationUtc??utc).millisecondsSinceEpoch/86400000.0,1,geo,0,15,input,output);
   }finally{calloc.free(eq);calloc.free(err);}
   if(!output[1].isFinite)throw StateError('Ay ufuk yüksekliği hesaplanamadı');return output[1]>=0;
  }finally{calloc.free(geo);calloc.free(input);calloc.free(output);}
 }
 ChartData calculate(DateTime utc,double lat,double lon,String system,{EphemerisMode mode=EphemerisMode.moshier,String path="",String jplFile="de431.eph",LunarNodeMode nodeMode=LunarNodeMode.trueNode}) {
  if(!lat.isFinite || !lon.isFinite || lat.abs()>=90 || lon.abs()>180 || !['P','K','W','E'].contains(system)) throw ArgumentError('Konum veya ev sistemi geçersiz');
  final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
  final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
  final house=lib.lookupFunction<HouseN,HouseD>('swe_houses');
  final xx=calloc<f.Double>(6), err=calloc<f.Char>(256), cusps=calloc<f.Double>(13), angles=calloc<f.Double>(10);
  try {
   if(mode!=EphemerisMode.moshier){
    if(path.isEmpty || !Directory(path).existsSync()) throw StateError('Efemeris klasörü bulunamadı');
    final p=path.toNativeUtf8();
    try {lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_ephe_path')(p.cast<f.Char>());} finally {calloc.free(p);}
    if(mode==EphemerisMode.jpl){
     validateJplFile(path,jplFile);
     final j=jplFile.toNativeUtf8();try{lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_jpl_file')(j.cast<f.Char>());}finally{calloc.free(j);}
    }
   }
   final planets=<Planet>[];
   const names=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn','Uranüs','Neptün','Plüton','Kuzey Ay Düğümü'];
   for(var i=0;i<names.length;i++) {
    err[0]=0;
    final result=calc(jd,i==10?lunarNodeId(nodeMode):i,engineFlag(mode)|256,xx,err);
    if(!engineMatches(result,mode)) {throw StateError('Efemeris hesaplama hatası: ${err.cast<Utf8>().toDartString()}');}
    if(!xx[0].isFinite || !xx[1].isFinite || !xx[3].isFinite) throw StateError('Geçersiz gezegen koordinatı');
    planets.add(Planet(names[i],xx[0],xx[3],latitude:xx[1]));
   }
   if(house(jd,lat,lon,system.codeUnitAt(0),cusps,angles)<0) {throw StateError('Seçilen ev sistemi bu konumda hesaplanamadı.');}
   if(!List.generate(12,(i)=>cusps[i+1]).every((x)=>x.isFinite)||!angles[0].isFinite||!angles[1].isFinite)throw StateError('Geçersiz ev koordinatı');
   return ChartData(planets,List.generate(12,(i)=>cusps[i+1]),angles[0],angles[1],settings:EngineSettings(mode:mode,path:path,jplFile:jplFile,nodeMode:nodeMode));
  } finally {calloc.free(xx);calloc.free(err);calloc.free(cusps);calloc.free(angles);}
 }
}
).hasMatch(name))throw StateError('JPL için uyumlu .eph dosyası gerekli; BSP/SPK desteklenmiyor.');
 final file=File('$path/$name');
 if(!file.existsSync())throw StateError('JPL dosyası bulunamadı: $name');
 final handle=file.openSync();
 try{
  final header=handle.readSync(8);
  if(header.length<8)throw StateError('JPL dosyası eksik veya bozuk');
  final magic=String.fromCharCodes(header);
  if(magic.startsWith('DAF/')||magic.startsWith('NAIF/'))throw StateError('SPICE dosyası Swiss JPL formatı değildir.');
 }finally{handle.closeSync();}
}
class EngineSettings {
 final EphemerisMode mode;
 final LunarNodeMode nodeMode;
 final String path, jplFile;
 const EngineSettings({this.mode=EphemerisMode.moshier,this.nodeMode=LunarNodeMode.trueNode,this.path='',this.jplFile='de431.eph'});
 ChartData calculate(Ephemeris engine,DateTime utc,double lat,double lon,String system)=>engine.calculate(utc,lat,lon,system,mode:mode,path:path,jplFile:jplFile,nodeMode:nodeMode);
}
class Planet {
 final String name; final double longitude, speed; final double? latitude;
 Planet(this.name,this.longitude,this.speed,{this.latitude});
}
Planet southLunarNode(Planet north) {
 if(north.name!='Kuzey Ay Düğümü'||!north.longitude.isFinite||!north.speed.isFinite)throw ArgumentError('Geçersiz Kuzey Ay Düğümü');
 return Planet('Güney Ay Düğümü',(north.longitude+180)%360,north.speed,latitude:north.latitude==null?null:-north.latitude!);
}
class ChartData {
 Planet get southNode=>southLunarNode(planets.firstWhere((p)=>p.name=='Kuzey Ay Düğümü'));
 final List<Planet> planets; final List<double> houses; final double asc,mc;
 final EngineSettings settings;
 ChartData(this.planets,this.houses,this.asc,this.mc,{this.settings=const EngineSettings()});
}
typedef CalcN = f.Int32 Function(f.Double,f.Int32,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef CalcD = int Function(double,int,int,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef HouseN = f.Int32 Function(f.Double,f.Double,f.Double,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Double>);
typedef HouseD = int Function(double,double,double,int,f.Pointer<f.Double>,f.Pointer<f.Double>);
class Ephemeris {
 final f.DynamicLibrary lib;
 Ephemeris():lib=_open();
 static f.DynamicLibrary _open(){
  try {return Platform.isIOS?f.DynamicLibrary.process():_openAndroid();}
  catch(e){throw StateError('Swiss Ephemeris native kütüphanesi yüklenemedi: $e');}
 }
 static f.DynamicLibrary _openAndroid(){
  try {return f.DynamicLibrary.open('libsweph.so');}
  catch (_) {return f.DynamicLibrary.open('libswe.so');}
 }
 String version(){
  final buffer=calloc<f.Char>(256);
  try {final fn=lib.lookupFunction<f.Pointer<f.Char> Function(f.Pointer<f.Char>),f.Pointer<f.Char> Function(f.Pointer<f.Char>)>('swe_version');
   fn(buffer);return buffer.cast<Utf8>().toDartString();
  } finally {calloc.free(buffer);}
 }
 void checkSymbols(){
  for(final name in ['swe_version','swe_calc_ut','swe_houses','swe_fixstar2_ut','swe_fixstar2_mag','swe_rise_trans','swe_heliacal_ut','swe_set_ephe_path','swe_set_jpl_file','swe_azalt']){
   if(!lib.providesSymbol(name))throw StateError('Eksik native fonksiyon: $name');
  }
 }
 double solarRa(DateTime utc,EngineSettings settings){
  final mode=settings.mode,path=settings.path,jplFile=settings.jplFile;
  final xx=calloc<f.Double>(6),err=calloc<f.Char>(256);
  try {
   if(mode!=EphemerisMode.moshier){
    if(path.isEmpty || !Directory(path).existsSync()) throw StateError('Efemeris klasörü bulunamadı');
    final p=path.toNativeUtf8();
    try {lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_ephe_path')(p.cast<f.Char>());} finally {calloc.free(p);}
    if(mode==EphemerisMode.jpl){
     validateJplFile(path,jplFile);
     final j=jplFile.toNativeUtf8();try{lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_jpl_file')(j.cast<f.Char>());}finally{calloc.free(j);}
    }
   }
   final result=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut')(2440587.5+utc.millisecondsSinceEpoch/86400000.0,0,engineFlag(mode)|2048,xx,err);
   if(!engineMatches(result,mode)||!xx[0].isFinite)throw StateError('Güneş RA hesaplanamadı: ${err.cast<Utf8>().toDartString()}');
   return xx[0];
  } finally {calloc.free(xx);calloc.free(err);}
 }
 bool moonAboveHorizon(DateTime utc,EngineSettings settings,double lat,double lon,{DateTime? orientationUtc}){
  final moon=settings.calculate(this,utc,lat,lon,'W').planets[1];
  final geo=calloc<f.Double>(3),input=calloc<f.Double>(3),output=calloc<f.Double>(3);
  try{geo[0]=lon;geo[1]=lat;input[0]=moon.longitude;input[1]=moon.latitude!;input[2]=1;
   final fn=lib.lookupFunction<f.Void Function(f.Double,f.Int32,f.Pointer<f.Double>,f.Double,f.Double,f.Pointer<f.Double>,f.Pointer<f.Double>),void Function(double,int,f.Pointer<f.Double>,double,double,f.Pointer<f.Double>,f.Pointer<f.Double>)>('swe_azalt');
   // Keep the event's equatorial coordinates, but use the requested horizon epoch.
   final eventJd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
   final eq=calloc<f.Double>(6),err=calloc<f.Char>(256);
   try{final flag=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut')(eventJd,1,engineFlag(settings.mode)|2048,eq,err);
    if(!engineMatches(flag,settings.mode))throw StateError('Ay ekvator koordinatı hesaplanamadı');
    input[0]=eq[0];input[1]=eq[1];
    fn(2440587.5+(orientationUtc??utc).millisecondsSinceEpoch/86400000.0,1,geo,0,15,input,output);
   }finally{calloc.free(eq);calloc.free(err);}
   if(!output[1].isFinite)throw StateError('Ay ufuk yüksekliği hesaplanamadı');return output[1]>=0;
  }finally{calloc.free(geo);calloc.free(input);calloc.free(output);}
 }
 ChartData calculate(DateTime utc,double lat,double lon,String system,{EphemerisMode mode=EphemerisMode.moshier,String path="",String jplFile="de431.eph",LunarNodeMode nodeMode=LunarNodeMode.trueNode}) {
  if(!lat.isFinite || !lon.isFinite || lat.abs()>=90 || lon.abs()>180 || !['P','K','W','E'].contains(system)) throw ArgumentError('Konum veya ev sistemi geçersiz');
  final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
  final calc=lib.lookupFunction<CalcN,CalcD>('swe_calc_ut');
  final house=lib.lookupFunction<HouseN,HouseD>('swe_houses');
  final xx=calloc<f.Double>(6), err=calloc<f.Char>(256), cusps=calloc<f.Double>(13), angles=calloc<f.Double>(10);
  try {
   if(mode!=EphemerisMode.moshier){
    if(path.isEmpty || !Directory(path).existsSync()) throw StateError('Efemeris klasörü bulunamadı');
    final p=path.toNativeUtf8();
    try {lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_ephe_path')(p.cast<f.Char>());} finally {calloc.free(p);}
    if(mode==EphemerisMode.jpl){
     validateJplFile(path,jplFile);
     final j=jplFile.toNativeUtf8();try{lib.lookupFunction<f.Void Function(f.Pointer<f.Char>),void Function(f.Pointer<f.Char>)>('swe_set_jpl_file')(j.cast<f.Char>());}finally{calloc.free(j);}
    }
   }
   final planets=<Planet>[];
   const names=['Güneş','Ay','Merkür','Venüs','Mars','Jüpiter','Satürn','Uranüs','Neptün','Plüton','Kuzey Ay Düğümü'];
   for(var i=0;i<names.length;i++) {
    err[0]=0;
    final result=calc(jd,i==10?lunarNodeId(nodeMode):i,engineFlag(mode)|256,xx,err);
    if(!engineMatches(result,mode)) {throw StateError('Efemeris hesaplama hatası: ${err.cast<Utf8>().toDartString()}');}
    if(!xx[0].isFinite || !xx[1].isFinite || !xx[3].isFinite) throw StateError('Geçersiz gezegen koordinatı');
    planets.add(Planet(names[i],xx[0],xx[3],latitude:xx[1]));
   }
   if(house(jd,lat,lon,system.codeUnitAt(0),cusps,angles)<0) {throw StateError('Seçilen ev sistemi bu konumda hesaplanamadı.');}
   if(!List.generate(12,(i)=>cusps[i+1]).every((x)=>x.isFinite)||!angles[0].isFinite||!angles[1].isFinite)throw StateError('Geçersiz ev koordinatı');
   return ChartData(planets,List.generate(12,(i)=>cusps[i+1]),angles[0],angles[1],settings:EngineSettings(mode:mode,path:path,jplFile:jplFile,nodeMode:nodeMode));
  } finally {calloc.free(xx);calloc.free(err);calloc.free(cusps);calloc.free(angles);}
 }
}
