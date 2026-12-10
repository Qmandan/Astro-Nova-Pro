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
 @override void initState(){super.initState(); path.text=widget.chart.settings.path; day=widget.chart.isDay??true;}
 @override void didUpdateWidget(covariant ExtraPanel oldWidget){super.didUpdateWidget(oldWidget);if(oldWidget.chart!=widget.chart){day=widget.chart.isDay??true;path.text=widget.chart.settings.path;result=null;error='';}}
 @override void dispose(){path.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Asteroidler, sabit yıldızlar ve özel noktalar'),children:[
 SwitchListTile(title:const Text('Gündüz haritası (elle değiştirilebilir)'),subtitle:Text(widget.chart.isDay==null?'Ufuk bilgisi yok; gündüz/gece seçimini elle doğrulayın.':'İlk seçim Güneş’in geometrik ufuk yüksekliğine göre yapılır.'),value:day,onChanged:(v)=>setState(()=>day=v)),
 if(widget.chart.vertex!=null)ListTile(title:const Text('Vertex'),subtitle:Text('Ev ${houseOf(widget.chart.vertex!,widget.chart.houses)}'),trailing:Text(degree(widget.chart.vertex!))),
 if(widget.chart.antiVertex!=null)ListTile(title:const Text('Anti-Vertex'),subtitle:Text('Ev ${houseOf(widget.chart.antiVertex!,widget.chart.houses)}'),trailing:Text(degree(widget.chart.antiVertex!))),
 for(final e in arabicLots(widget.chart,day:day).entries)ListTile(title:Text(e.key),trailing:Text(degree(e.value))),
 Text('Motor: ${widget.chart.settings.mode.name} • Zodyak: ${widget.chart.settings.ayanamsa?.name??"Tropikal"}. Desteklenmeyen cisimler hata olarak gösterilir.'),
 TextField(controller:path,decoration:const InputDecoration(labelText:'Yerel efemeris klasörü yolu')),
 FilledButton(onPressed:(){setState((){result=null;error='';try{final s=widget.chart.settings; if(path.text.trim().isEmpty&&s.mode!=EphemerisMode.moshier)throw FormatException('Efemeris klasörü gerekli.');result=calculateExtra(widget.utc,path.text.trim(),settings:EngineSettings(mode:s.mode,path:path.text.trim(),jplFile:s.jplFile,ayanamsa:s.ayanamsa,nodeMode:s.nodeMode));}catch(e){error=e.toString();}});},child:const Text('Ek gök cisimlerini hesapla')),
 Text(error),if(result!=null)...[for(final e in result!.positions.entries)ListTile(title:Text(e.key),subtitle:Text('Ev ${houseOf(e.value,widget.chart.houses)}'),trailing:Text(degree(e.value))),for(final e in result!.errors.entries)ListTile(title:Text(e.key),subtitle:Text(e.value))]
 ]);
}
