import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'catalog_engine.dart';
import 'research.dart';
import 'star_motion.dart';
import 'star_events.dart';
class ResearchPanel extends StatefulWidget {
 final CatalogReport report;final DateTime utc;final String path;final double lat,lon;
 const ResearchPanel({super.key,required this.report,required this.utc,required this.path,required this.lat,required this.lon});
 @override State<ResearchPanel> createState()=>_ResearchState();
}
class _ResearchState extends State<ResearchPanel>{
 String? selected,other;String error='',result='';bool busy=false;
 final year=TextEditingController(text:'1900'),note=TextEditingController();
 @override void dispose(){year.dispose();note.dispose();super.dispose();}
 @override Widget build(BuildContext context){final entries=widget.report.positions.map((p)=>p.entry).toList();if(entries.isEmpty)return const SizedBox.shrink();final e=entries.firstWhere((e)=>e.key==(selected??entries.first.key));final stars=entries.where((x)=>x.number==null&&x.key!=e.key).toList();
 return ExpansionTile(title:const Text('Asteroid ve yıldız araştırma merkezi'),children:[
 DropdownButton<String>(isExpanded:true,value:e.key,items:entries.map((x)=>DropdownMenuItem(value:x.key,child:Text(x.name))).toList(),onChanged:busy?null:(v)=>setState((){selected=v;other=null;result='';note.clear();})),
 TextField(controller:year,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Karşılaştırma yılı (1 Ocak UTC)')),
 FilledButton(onPressed:busy?null:()async{setState((){busy=true;error='';result='';});try{final y=int.parse(year.text);if(y<1||y>9999)throw FormatException('Yıl 1–9999 olmalı');final dates=[DateTime.utc(y),widget.utc],path=widget.path;final rows=await Isolate.run(()=>historicalPositions(dates,path,[e]));final lines=<String>[];for(final r in rows){for(final p in r.report.positions){lines.add('${r.utc.toIso8601String()} • Boylam ${p.longitude.toStringAsFixed(6)}° • RA ${p.ra.toStringAsFixed(6)}° • Dek ${p.declination.toStringAsFixed(6)}°');}lines.addAll(r.report.errors.values);}if(rows.every((r)=>r.report.positions.isNotEmpty)){lines.add('Net boylam farkı: ${longitudeChange(rows.first.report.positions.first.longitude,rows.last.report.positions.first.longitude).toStringAsFixed(6)}° (presesyon ve diğer etkiler birlikte)');}if(mounted)setState(()=>result=lines.join('\n'));}catch(x){if(mounted)setState(()=>error='$x');}finally{if(mounted)setState(()=>busy=false);}},child:const Text('Tarihsel konumları karşılaştır')),
 if(e.number==null)OutlinedButton(onPressed:busy?null:()async{setState((){busy=true;error='';result='';});try{final y=int.parse(year.text);if(y<1||y>9999)throw FormatException('Yıl 1–9999 olmalı');final a=DateTime.utc(y),b=widget.utc,path=widget.path;final m=await Isolate.run(()=>compareMotion(e,a,b,path));if(mounted)setState(()=>result='J2000 RA değişimi: ${m.fixedRaChange.toStringAsFixed(6)}°\nJ2000 deklinasyon değişimi: ${m.fixedDecChange.toStringAsFixed(6)}°\nTarih ekvatoru çerçeve farkı (RA): ${m.frameRaChange.toStringAsFixed(6)}°\nÇerçeve farkı (Dek): ${m.frameDecChange.toStringAsFixed(6)}°\nSabit çerçeve farkı saf öz hareket değildir; paralaks ve model etkileri içerebilir.');}catch(x){if(mounted)setState(()=>error='$x');}finally{if(mounted)setState(()=>busy=false);}},child:const Text('J2000 / tarih ekvatoru karşılaştır')),
 if(e.number==null&&stars.isNotEmpty)...[DropdownButton<String>(isExpanded:true,value:other??stars.first.key,items:stars.map((x)=>DropdownMenuItem(value:x.key,child:Text(x.name))).toList(),onChanged:busy?null:(v)=>setState(()=>other=v)),OutlinedButton(onPressed:busy?null:()async{setState((){busy=true;error='';result='';});try{final b=stars.firstWhere((x)=>x.key==(other??stars.first.key)),utc=widget.utc,path=widget.path,lat=widget.lat,lon=widget.lon;final lines=await Isolate.run((){final aEvents=starEvents(e,utc,path,lat,lon),bEvents=starEvents(b,utc,path,lat,lon);final matches=compareEvents(aEvents,bEvents,4);return [...matches.map((m)=>'${m.first} / ${m.second}: ${m.firstUtc.toIso8601String()} / ${m.secondUtc.toIso8601String()} (${m.minutes.toStringAsFixed(2)} dk)'),...aEvents.where((x)=>x.error!=null).map((x)=>'${e.name}: ${x.error}'),...bEvents.where((x)=>x.error!=null).map((x)=>'${b.name}: ${x.error}')];});if(mounted)setState(()=>result=lines.isEmpty?'Sonraki geçişlerde eşleşme yok':lines.join('\n'));}catch(x){if(mounted)setState(()=>error='$x');}finally{if(mounted)setState(()=>busy=false);}},child:const Text('UTC paran karşılaştır (4 dk)'))],
 Text(error),SelectableText(result),TextField(controller:note,maxLines:4,decoration:const InputDecoration(labelText:'Kişisel gösterge notu')),
 OutlinedButton(onPressed:()async{final p=await SharedPreferences.getInstance();if(mounted)setState(()=>note.text=p.getString('researchNote:${e.key}')??'');},child:const Text('Notu yükle')),
 OutlinedButton(onPressed:()async{final p=await SharedPreferences.getInstance();await p.setString('researchNote:${e.key}',note.text);if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Not kaydedildi')));},child:const Text('Notu kaydet'))]);}
}
