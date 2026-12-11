import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'ephemeris_store.dart';
import 'hamburg.dart';
import 'midpoints.dart';
class HamburgPanel extends StatefulWidget {
 final ChartData chart; final DateTime utc;
 const HamburgPanel({super.key,required this.chart,required this.utc});
 @override State<HamburgPanel> createState()=>_HamburgPanelState();
}
class _HamburgPanelState extends State<HamburgPanel>{
 HamburgResult? result; String message=''; double dial=90,orb=1; int target=0;
 int generation=0;
 @override void didUpdateWidget(covariant HamburgPanel oldWidget){
  super.didUpdateWidget(oldWidget);
  if(oldWidget.utc!=widget.utc||oldWidget.chart!=widget.chart){generation++;result=null;target=0;message='';}
 }
 Future<void> load() async {final request=++generation;final utc=widget.utc;try{final dir=await EphemerisStore.directory();final r=hamburgPoints(utc,dir.path);if(mounted&&request==generation)setState((){result=r;target=0;message='';});}catch(e){if(mounted&&request==generation)setState(()=>message='$e');}}
 @override Widget build(BuildContext context){
 final points=[...widget.chart.planets,Planet('ASC',widget.chart.asc,0),Planet('MC',widget.chart.mc,0),...?result?.points];
 final t=points[target];
 final hits=planetPictures(points).where((p)=>!identical(t,p.a)&&!identical(t,p.b)&&!identical(t,p.c)&&dialDistance(t.longitude,p.longitude,dial)<=orb).toList()..sort((a,b)=>dialDistance(t.longitude,a.longitude,dial).compareTo(dialDistance(t.longitude,b.longitude,dial)));
 return ExpansionTile(title:const Text('Hamburg astrolojisi'),children:[const Text('Varsayımsal göstergeler • Moshier tabanlı ayrı hesaplama • bilimsel gök cismi değildir.'),OutlinedButton(onPressed:load,child:const Text('Sekiz Hamburg göstergesini hesapla')),Text(message),for(final p in result?.points??<Planet>[])ListTile(title:Text(p.name),trailing:Text('${p.longitude.toStringAsFixed(4)}°')),for(final e in result?.errors.entries??<MapEntry<String,String>>[])Text('${e.key}: ${e.value}'),DropdownButton<double>(value:dial,items:[22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(d)=>setState(()=>dial=d!)),DropdownButton<int>(value:target,items:List.generate(points.length,(i)=>DropdownMenuItem(value:i,child:Text(points[i].name))),onChanged:(i)=>setState(()=>target=i!)),Text('Orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:60,onChanged:(v)=>setState(()=>orb=v)),Text('${hits.length} gezegen resmi (ilk 100)'),for(final p in hits.take(100))ListTile(title:Text('${t.name} = ${p.a.name} + ${p.b.name} − ${p.c.name}'),trailing:Text('${dialDistance(t.longitude,p.longitude,dial).toStringAsFixed(3)}°'))]);
 }
}
