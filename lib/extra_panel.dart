import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'analysis.dart';
import 'extra_points.dart';
class ExtraPanel extends StatefulWidget {
 final ChartData chart; final DateTime utc;
 const ExtraPanel({super.key,required this.chart,required this.utc});
 @override State<ExtraPanel> createState()=>_ExtraPanelState();
}
class _ExtraPanelState extends State<ExtraPanel>{
 final path=TextEditingController(); bool day=true; ExtraResult? result; String error='';
 @override void initState(){super.initState(); final sun=widget.chart.planets.firstWhere((p)=>p.name=='Güneş'); final h=houseOf(sun.longitude,widget.chart.houses);day=h>=7;}
 @override void dispose(){path.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Asteroidler, sabit yıldızlar ve Arap noktaları'),children:[
 SwitchListTile(title:const Text('Gündüz haritası (elle değiştirilebilir)'),subtitle:const Text('İlk seçim Güneş’in evine göre önerilir.'),value:day,onChanged:(v)=>setState(()=>day=v)),
 for(final e in arabicLots(widget.chart,day:day).entries)ListTile(title:Text(e.key),trailing:Text(degree(e.value))),
 TextField(controller:path,decoration:const InputDecoration(labelText:'Yerel efemeris klasörü yolu')),
 FilledButton(onPressed:(){setState((){result=null;error='';try{if(path.text.trim().isEmpty)throw FormatException('Efemeris klasörü gerekli.');result=calculateExtra(widget.utc,path.text.trim());}catch(e){error=e.toString();}});},child:const Text('Ek gök cisimlerini hesapla')),
 Text(error),if(result!=null)...[for(final e in result!.positions.entries)ListTile(title:Text(e.key),subtitle:Text('Ev ${houseOf(e.value,widget.chart.houses)}'),trailing:Text(degree(e.value))),for(final e in result!.errors.entries)ListTile(title:Text(e.key),subtitle:Text(e.value))]
 ]);
}
