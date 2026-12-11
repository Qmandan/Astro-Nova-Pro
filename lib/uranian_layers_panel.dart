import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'predictive.dart';
import 'uranian_factor.dart';
import 'uranian_layers.dart';
import 'uranian_formula_panel.dart';

class UranianLayersPanel extends StatefulWidget {
 final ChartData natal;
 final DateTime birth;
 final double lat,lon;
 final String system;
 const UranianLayersPanel({super.key,required this.natal,required this.birth,required this.lat,required this.lon,required this.system});
 @override State<UranianLayersPanel> createState()=>_UranianLayersPanelState();
}
class _UranianLayersPanelState extends State<UranianLayersPanel>{
 final selected={UranianLayer.natal,UranianLayer.transit};
 final date=TextEditingController(text:DateTime.now().toUtc().toIso8601String().substring(0,16));
 List<UranianFactor>? factors;
 String error='';
 @override void dispose(){date.dispose();super.dispose();}
 void calculate(){
  setState((){
   factors=null;error='';
   try{
    final raw=date.text.trim();
    final target=DateTime.tryParse(raw+'Z');
    if(target==null||target.toIso8601String().substring(0,16)!=raw)throw FormatException('UTC tarih biçimi: YYYY-MM-DDTHH:mm');
    final engine=Predictive(Ephemeris(),widget.lat,widget.lon,widget.system,settings:widget.natal.settings);
    factors=calculateUranianLayers(engine,widget.birth.toUtc(),target,selected);
   }catch(e){error='$e';}
  });
 }
 @override Widget build(BuildContext context){
  final current=factors;
  return ExpansionTile(title:const Text('Çok katmanlı Uranyen hesaplama'),children:[
   const Text('Hedef tarih ve saat UTC olarak girilir. Transit konumu doğum yeri olarak alınır.'),
   TextField(controller:date,decoration:const InputDecoration(labelText:'Hedef UTC (YYYY-MM-DDTHH:mm)'),onChanged:(_)=>setState(()=>factors=null)),
   for(final entry in const {UranianLayer.natal:'Natal',UranianLayer.transit:'Transit',UranianLayer.solarArc:'Solar Arc',UranianLayer.progressed:'Sekonder progres'}.entries)
    CheckboxListTile(title:Text(entry.value),value:selected.contains(entry.key),onChanged:(v)=>setState((){if(v==true){selected.add(entry.key);}else{selected.remove(entry.key);}factors=null;})),
   OutlinedButton(onPressed:selected.isEmpty?null:calculate,child:const Text('Katmanları hesapla')),
   if(error.isNotEmpty)Text(error),
   if(current!=null)...[
    Text('${current.length} gösterge'),
    UranianFormulaPanel(positions:uranianFactorPositions(current),factorLabels:{for(final f in current)f.id.key:f.label}),
   ]
  ]);
 }
}
