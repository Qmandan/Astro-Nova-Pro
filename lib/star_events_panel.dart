import 'dart:isolate';
import 'package:flutter/material.dart';
import 'catalog_engine.dart';
import 'star_events.dart';
import 'cosmic_events.dart';
class StarEventsPanel extends StatefulWidget{
 final CatalogReport report;final DateTime utc;final String path;final double lat,lon;
 const StarEventsPanel({super.key,required this.report,required this.utc,required this.path,required this.lat,required this.lon});
 @override State<StarEventsPanel> createState()=>_State();
}
class _State extends State<StarEventsPanel>{
 CosmicReport? cosmic; final tolerance=TextEditingController(text:'4');
 String? selected;bool refr=true,hel=false,busy=false;String error='';List<StarEvent> events=[];
 final altitude=TextEditingController(text:'0'),pressure=TextEditingController(text:'1013.25'),temp=TextEditingController(text:'15');
 @override void dispose(){tolerance.dispose();altitude.dispose();pressure.dispose();temp.dispose();super.dispose();}
 @override Widget build(BuildContext context){final stars=widget.report.positions.where((p)=>p.entry.number==null).toList();if(stars.isEmpty)return const SizedBox.shrink();return ExpansionTile(title:const Text('Yıldız doğuş, batış ve helyak olaylar'),children:[
 DropdownButton<String>(isExpanded:true,value:selected??stars.first.entry.key,items:stars.map((p)=>DropdownMenuItem(value:p.entry.key,child:Text(p.entry.name))).toList(),onChanged:busy?null:(v)=>setState(()=>selected=v)),
 for(final e in {'Rakım (m)':altitude,'Basınç (hPa)':pressure,'Sıcaklık (°C)':temp}.entries)TextField(controller:e.value,keyboardType:const TextInputType.numberWithOptions(decimal:true,signed:true),decoration:InputDecoration(labelText:e.key)),
 SwitchListTile(title:const Text('Atmosferik kırılma (doğuş/batış)'),value:refr,onChanged:busy?null:(v)=>setState(()=>refr=v)),
 SwitchListTile(title:const Text('Helyak ve akronikal olayları da ara'),value:hel,onChanged:busy?null:(v)=>setState(()=>hel=v)),
 const Text('Başlangıç: harita zamanı. Sonraki olaylar UTC olarak gösterilir. Helyak model: %40 nem, varsayılan görüş ve gözlemci parametreleri; gerçek gözlem garantisi değildir.'),
 FilledButton(onPressed:busy?null:()async{setState((){busy=true;error='';events=[];});try{final e=stars.firstWhere((p)=>p.entry.key==(selected??stars.first.entry.key)).entry;final date=widget.utc,path=widget.path,lat=widget.lat,lon=widget.lon,a=double.parse(altitude.text),p=double.parse(pressure.text),t=double.parse(temp.text),r=refr,h=hel;if(!a.isFinite||!p.isFinite||!t.isFinite||p<=0||t<=-273.15)throw FormatException('Atmosfer değerleri geçersiz');final result=await Isolate.run(()=>starEvents(e,date,path,lat,lon,altitude:a,pressure:p,temperature:t,refraction:r,heliacal:h));if(mounted)setState(()=>events=result);}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}},child:Text(busy?'Hesaplanıyor…':'Olayları hesapla')),
 TextField(controller:tolerance,keyboardType:const TextInputType.numberWithOptions(decimal:true),decoration:const InputDecoration(labelText:'Kozmik olay toleransı (dakika)')),
 const Text('366 günlük tarama: yıldız ve Güneş aynı ufuk geçişi. Görünürlük tahmini değildir.'),
 FilledButton(onPressed:busy?null:()async{setState((){busy=true;error='';cosmic=null;});try{final e=stars.firstWhere((p)=>p.entry.key==(selected??stars.first.entry.key)).entry;final date=widget.utc,path=widget.path,lat=widget.lat,lon=widget.lon,a=double.parse(altitude.text),p=double.parse(pressure.text),t=double.parse(temp.text),r=refr,tol=double.parse(tolerance.text);final result=await Isolate.run(()=>scanCosmic(e,date,path,lat,lon,altitude:a,pressure:p,temperature:t,refraction:r,tolerance:tol));if(mounted)setState(()=>cosmic=result);}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}},child:const Text('Kozmik olayları tara')),
 if(cosmic!=null)...[Text('${cosmic!.matches.length} eşleşme'),for(final m in cosmic!.matches)ListTile(title:Text(m.label),subtitle:Text('Yıldız ${m.starUtc.toIso8601String()} / Güneş ${m.sunUtc.toIso8601String()} • ${m.offsetMinutes.toStringAsFixed(2)} dk')),for(final e in cosmic!.errors.take(20))Text(e)],
 Text(error),for(final e in events)ListTile(title:Text(e.label),subtitle:Text(e.utc?.toIso8601String()??e.error??'Bulunamadı'))]);}
}
