import 'dart:ffi' as f;
import 'package:ffi/ffi.dart';
import 'ephemeris.dart';
import 'extra_points.dart';
import 'catalog.dart';
typedef RiseN=f.Int32 Function(f.Double,f.Int32,f.Pointer<f.Char>,f.Int32,f.Int32,f.Pointer<f.Double>,f.Double,f.Double,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef RiseD=int Function(double,int,f.Pointer<f.Char>,int,int,f.Pointer<f.Double>,double,double,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef HelN=f.Int32 Function(f.Double,f.Pointer<f.Double>,f.Pointer<f.Double>,f.Pointer<f.Double>,f.Pointer<f.Char>,f.Int32,f.Int32,f.Pointer<f.Double>,f.Pointer<f.Char>);
typedef HelD=int Function(double,f.Pointer<f.Double>,f.Pointer<f.Double>,f.Pointer<f.Double>,f.Pointer<f.Char>,int,int,f.Pointer<f.Double>,f.Pointer<f.Char>);
DateTime fromJulian(double jd)=>DateTime.fromMillisecondsSinceEpoch(((jd-2440587.5)*86400000).round(),isUtc:true);
class StarEvent {final String label;final DateTime? utc;final String? error;const StarEvent(this.label,this.utc,this.error);}
List<StarEvent> starEvents(CatalogEntry entry,DateTime start,String path,double lat,double lon,{double altitude=0,double pressure=1013.25,double temperature=15,bool refraction=true,bool heliacal=false,int? bodyId,bool discCenter=false,EngineSettings? settings})=> withSwiss(settings??EngineSettings(path:path, mode:EphemerisMode.swiss), () {
 if((entry.number!=null&&bodyId==null)||![lat,lon,altitude,pressure,temperature].every((v)=>v.isFinite)||pressure<0||temperature<=-273.15||lat.abs()>=90||lon.abs()>180)throw ArgumentError('Yıldız veya konum geçersiz');
 final engine=Ephemeris();
 if(settings!=null)engine.solarRa(start,settings);
 final lib=engine.lib;
 final rise=lib.lookupFunction<RiseN,RiseD>('swe_rise_trans');
 final set=lib.lookupFunction<PathN,PathD>('swe_set_ephe_path');
 final dir=path.toNativeUtf8(),name=entry.query.toNativeUtf8(),buf=calloc<f.Char>(256),err=calloc<f.Char>(256),geo=calloc<f.Double>(3),atm=calloc<f.Double>(4),obs=calloc<f.Double>(6),out=calloc<f.Double>(50);
 final jd=2440587.5+start.millisecondsSinceEpoch/86400000.0;
 try{if(name.length>=256)throw ArgumentError('Yıldız adı çok uzun');if(settings==null)set(dir.cast<f.Char>());geo[0]=lon;geo[1]=lat;geo[2]=altitude;atm[0]=pressure;atm[1]=temperature;atm[2]=40;atm[3]=0;obs[0]=36;obs[1]=1;
 final results=<StarEvent>[];
 void run(String label,int Function() call){try{for(var i=0;i<=name.length;i++){buf[i]=name.cast<f.Char>()[i];}err[0]=0;out[0]=0;final ret=call();results.add(ret>=0&&out[0].isFinite&&out[0]>=jd?StarEvent(label,fromJulian(out[0]),null):StarEvent(label,null,'Kod $ret: ${err.cast<Utf8>().toDartString()}'));}catch(e){results.add(StarEvent(label,null,'$e'));}}
 for(final e in const {1:'Doğuş',2:'Batış',4:'Üst meridyen',8:'Alt meridyen'}.entries){run(e.value,()=>rise(jd,bodyId??0,bodyId==null?buf:f.nullptr,settings==null?2:engineFlag(settings.mode),e.key|(!refraction&&e.key<=2?512:0)|(discCenter&&e.key<=2?256:0),geo,pressure,temperature,out,err));}
 if(heliacal&&bodyId==null){final hel=lib.lookupFunction<HelN,HelD>('swe_heliacal_ut');for(final e in const {1:'Helyak doğuş',2:'Helyak batış',3:'Akşam ilk görünüş',4:'Sabah son görünüş',5:'Akronikal doğuş',6:'Akronikal batış'}.entries){run(e.value,()=>hel(jd,geo,atm,obs,buf,e.key,2,out,err));}}
 return results;
 }finally{for(final p in [dir,name,buf,err,geo,atm,obs,out]){calloc.free(p);}}
});
