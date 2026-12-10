import 'dart:isolate';
import 'package:flutter/material.dart';
import 'asteroid_transits.dart';
import 'catalog_engine.dart';
import 'catalog_wheel.dart';
import 'ephemeris.dart';
class AsteroidTransitPanel extends StatefulWidget {
 final ChartData natal; final CatalogReport report; final String path,system; final double lat,lon;
 const AsteroidTransitPanel({super.key,required this.natal,required this.report,required this.path,required this.lat,required this.lon,required this.system});
 @override State<AsteroidTransitPanel> createState()=>_State();
}
class _State extends State<AsteroidTransitPanel>{
 final start=TextEditingController(text:DateTime.now().toUtc().toIso8601String().substring(0,10)),days=TextEditingController(text:'30');
 List<TransitEvent> events=[]; bool busy=false,returnsOnly=false; String error='';
 @override void dispose(){start.dispose();days.dispose();super.dispose();}
 Future<void> run()async{setState((){busy=true;error='';events=[];});try{final a=DateTime.parse('${start.text.trim()}T00:00:00Z'),b=a.add(Duration(days:int.parse(days.text)));final path=widget.path,natal=widget.natal,report=widget.report,lat=widget.lat,lon=widget.lon,system=widget.system;final result=await Isolate.run(()=>catalogTransits(a,b,path,natal,report,lat,lon,system));if(mounted)setState(()=>events=result);}catch(e){if(mounted)setState(()=>error='$e');}finally{if(mounted)setState(()=>busy=false);}}
 String name(String k){for(final p in widget.report.positions){if(p.entry.key==k)return p.entry.name;}return k;}
 void showReturn(TransitEvent e){try{final chart=widget.natal.settings.calculate(Ephemeris(),e.utc,widget.lat,widget.lon,widget.system);final report=calculateCatalog(e.utc,widget.path,widget.report.positions.where((p)=>p.entry.number!=null).map((p)=>p.entry).toList(),ayanamsa:widget.natal.settings.ayanamsa);showDialog(context:context,builder:(c)=>AlertDialog(title:Text('${name(e.moving)} dönüşü'),content:SizedBox(width:400,child:SingleChildScrollView(child:Column(children:[Text(e.utc.toIso8601String()),CatalogWheelPanel(chart:chart,report:report,starOrb:1,asteroidOrb:2),for(final err in report.errors.values)Text(err)]))),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Kapat'))]));}catch(e){setState(()=>error='$e');}}
 @override Widget build(BuildContext context){final visible=events.where((e)=>!returnsOnly||e.isReturn).toList();return ExpansionTile(title:const Text('Asteroid transitleri ve dönüşler'),children:[TextField(controller:start,decoration:const InputDecoration(labelText:'Başlangıç UTC (YYYY-MM-DD)')),TextField(controller:days,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Gün (1–366)')),FilledButton(onPressed:busy?null:run,child:Text(busy?'Hesaplanıyor…':'Transitleri tara')),Text(error),SwitchListTile(title:const Text('Yalnız asteroid dönüşleri'),value:returnsOnly,onChanged:(v)=>setState(()=>returnsOnly=v)),Text('${visible.length} olay • UTC'),SizedBox(height:320,child:ListView.builder(itemCount:visible.length,itemBuilder:(c,i){final e=visible[i];return ListTile(title:Text('${name(e.moving)} – ${name(e.target)} ${e.angle}° ${e.retro?'R':''}'),subtitle:Text(e.utc.toIso8601String()),onTap:e.isReturn?()=>showReturn(e):null,trailing:e.isReturn?const Icon(Icons.open_in_new):null);} ))]);}
}
