import 'dart:isolate';
import 'package:flutter/material.dart';
import 'catalog_engine.dart';
import 'daily_paran.dart';
class DailyParanPanel extends StatefulWidget {
 final CatalogReport report;final DateTime utc;final String path;final double lat,lon;
 const DailyParanPanel({super.key,required this.report,required this.utc,required this.path,required this.lat,required this.lon});
 @override State<DailyParanPanel> createState()=>_State();
}
class _State extends State<DailyParanPanel>{
 double tolerance=4;bool busy=false,refract=true;String result='';
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Günlük UTC paran analizi'),children:[
 Text('UTC günü: ${widget.utc.toUtc().toIso8601String().substring(0,10)}'),
 Text('Tolerans: ${tolerance.toStringAsFixed(1)} dakika'),Slider(value:tolerance,min:0,max:30,divisions:60,onChanged:busy?null:(v)=>setState(()=>tolerance=v)),
 SwitchListTile(title:const Text('Atmosferik kırılma'),value:refract,onChanged:busy?null:(v)=>setState(()=>refract=v)),
 FilledButton(onPressed:busy?null:()async{setState((){busy=true;result='';});try{final entries=widget.report.positions.map((p)=>p.entry).toList(),utc=widget.utc,path=widget.path,lat=widget.lat,lon=widget.lon,t=tolerance,r=refract;final report=await Isolate.run(()=>dailyParans(utc,path,lat,lon,entries,t,refraction:r));if(mounted)setState(()=>result=[if(report.matches.isEmpty)'Eşleşme bulunamadı',...report.matches,...report.errors].join('\n'));}catch(e){if(mounted)setState(()=>result='$e');}finally{if(mounted)setState(()=>busy=false);}},child:const Text('Günlük paranları hesapla')),if(busy)const LinearProgressIndicator(),SelectableText(result)]);
}
