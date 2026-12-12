import 'package:flutter/material.dart';
import 'package:sweph/sweph.dart';
import 'ephemeris.dart';
import 'ephemeris_store.dart';

// Locally extended wrapper exposes native flags; strict FFI remains authoritative.
class SwephBridgePanel extends StatefulWidget {
 const SwephBridgePanel({super.key});
 @override State<SwephBridgePanel> createState()=>_SwephBridgePanelState();
}
class _SwephBridgePanelState extends State<SwephBridgePanel>{
 bool busy=false;
 String report='Henüz karşılaştırılmadı.';
 Future<void> check() async {
  setState(()=>busy=true);
  try {
   final dir=await EphemerisStore.directory();
   await Sweph.init(epheFilesPath:dir.path);
   final engine=Ephemeris();
   final utc=DateTime.utc(2025,1,1);
   withSwiss(EngineSettings(mode:EphemerisMode.swiss,path:dir.path),(){
   final chart=engine.calculate(utc,38.4237,27.1428,'P',mode:EphemerisMode.swiss,path:dir.path);
   final jd=2440587.5+utc.millisecondsSinceEpoch/86400000.0;
   var maxLon=0.0,maxSpeed=0.0;
   for(var i=0;i<chart.planets.length;i++){
    final result=Sweph.swe_calc_ut_with_flags(jd,HeavenlyBody(i==10?11:i),const SwephFlag(258));
    if(!engineMatches(result.flags,EphemerisMode.swiss))throw StateError('Sweph motor değişimi: ${result.flags} ${result.warning}');
    final p=result.coordinates;
    final d=((p.longitude-chart.planets[i].longitude+540)%360-180).abs();
    final v=(p.speedInLongitude-chart.planets[i].speed).abs();
    if(!d.isFinite||!v.isFinite)throw StateError('Geçersiz koordinat');
    if(d>maxLon)maxLon=d;if(v>maxSpeed)maxSpeed=v;
   }
   if(mounted)setState(()=>report='Sweph ${Sweph.swe_version()} / FFI ${engine.version()}\n11 gösterge: en büyük boylam farkı $maxLon°, hız farkı $maxSpeed°/gün.\n${maxLon<=1e-6&&maxSpeed<=1e-6?'Tolerans içinde':'Tolerans dışında'} (bağımsız astronomik doğrulama değildir).');
   });
  }catch(e){if(mounted)setState(()=>report='Karşılaştırma yapılamadı: $e');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Sweph.dart motor karşılaştırması (deneysel)'),children:[Text(report),OutlinedButton(onPressed:busy?null:check,child:const Text('11 göstergeyi karşılaştır'))]);
}
