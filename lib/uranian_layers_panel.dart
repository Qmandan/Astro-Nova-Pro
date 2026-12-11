import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'ephemeris_store.dart';
import 'catalog.dart';
import 'hamburg.dart';
import 'uranian_layer_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
 final hamburg=hamburgNames.toSet();
 final asteroids=<int>{};
 final asteroidInput=TextEditingController();
 bool ready=false,busy=false;
 Future<void> saves=Future.value();
 @override void initState(){super.initState();restore();}
 Future<void> restore() async {
  try{
   final p=await SharedPreferences.getInstance();
   if(!mounted)return;
   setState((){
    final h=p.getStringList('uranian.layers.hamburg.v1');
    if(h!=null){hamburg.clear();hamburg.addAll(h.where(hamburgNames.contains));}
    asteroids.addAll((p.getStringList('uranian.layers.asteroids.v1')??[]).map(int.tryParse).whereType<int>().where((n)=>n>=1&&n<=1999990000));
    ready=true;
   });
  }catch(e){if(mounted)setState(()=>error='$e');}
 }
 void change(void Function() action){
  setState((){action();factors=null;error='';});
  final h=hamburg.toList(),a=asteroids.map((n)=>'$n').toList();
  saves=saves.then((_) async {
   try{final p=await SharedPreferences.getInstance();
    if(!await p.setStringList('uranian.layers.hamburg.v1',h)||!await p.setStringList('uranian.layers.asteroids.v1',a))throw StateError('Seçimler kaydedilemedi');
   }catch(e){if(mounted)setState(()=>error='$e');}
  });
 }
 List<UranianFactor>? factors;
 String error='';
 @override void dispose(){date.dispose();asteroidInput.dispose();super.dispose();}
 Future<void> calculate() async {
  setState((){factors=null;error='';busy=true;});
  final rawDate=date.text.trim();
  final layers=Set<UranianLayer>.of(selected),h=Set<String>.of(hamburg),a=Set<int>.of(asteroids);
  try{
    final raw=rawDate;
    final target=DateTime.tryParse(raw+'Z');
    if(target==null||target.toIso8601String().substring(0,16)!=raw)throw FormatException('UTC tarih biçimi: YYYY-MM-DDTHH:mm');
    final engine=Predictive(Ephemeris(),widget.lat,widget.lon,widget.system,settings:widget.natal.settings);
    final dir=await EphemerisStore.directory();
    if(!mounted)return;
    final result=[...calculateUranianLayers(engine,widget.birth.toUtc(),target,layers),...calculateUranianCatalogLayers(engine,widget.birth.toUtc(),target,layers,dir.path,hamburg:h,asteroids:a)];
    uranianFactorPositions(result);
    setState(()=>factors=result);
   }catch(e){if(mounted)setState(()=>error='$e');}
   finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context){
  final current=factors;
  return ExpansionTile(title:const Text('Çok katmanlı Uranyen hesaplama'),children:[
   const Text('Hedef tarih ve saat UTC olarak girilir. Transit konumu doğum yeri olarak alınır.'),
   TextField(enabled:!busy,controller:date,decoration:const InputDecoration(labelText:'Hedef UTC (YYYY-MM-DDTHH:mm)'),onChanged:(_)=>setState(()=>factors=null)),
   for(final entry in const {UranianLayer.natal:'Natal',UranianLayer.transit:'Transit',UranianLayer.solarArc:'Solar Arc',UranianLayer.progressed:'Sekonder progres'}.entries)
    CheckboxListTile(title:Text(entry.value),value:selected.contains(entry.key),onChanged:busy?null:(v)=>setState((){if(v==true){selected.add(entry.key);}else{selected.remove(entry.key);}factors=null;})),
   ExpansionTile(title:Text('Hamburg (${hamburg.length})'),children:[
    for(final n in hamburgNames)CheckboxListTile(title:Text(n),value:hamburg.contains(n),onChanged:!ready||busy?null:(v)=>change((){if(v==true){hamburg.add(n);}else{hamburg.remove(n);}}))
   ]),
   ExpansionTile(title:Text('Asteroitler (${asteroids.length})'),children:[
    TextField(enabled:ready&&!busy,controller:asteroidInput,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Asteroit numarası')),
    OutlinedButton(onPressed:!ready||busy?null:(){final n=int.tryParse(asteroidInput.text.trim());if(n==null||n<1||n>1999990000){setState(()=>error='Geçersiz asteroit numarası');return;}change(()=>asteroids.add(n));asteroidInput.clear();},child:const Text('Ekle')),
    for(final n in {...asteroidNames.keys,...asteroids})CheckboxListTile(title:Text('${asteroid(n).name} ($n)'),value:asteroids.contains(n),onChanged:!ready||busy?null:(v)=>change((){if(v==true){asteroids.add(n);}else{asteroids.remove(n);}}))
   ]),
   OutlinedButton(onPressed:!ready||busy||selected.isEmpty?null:calculate,child:const Text('Katmanları hesapla')),
   if(error.isNotEmpty)Text(error),
   if(current!=null)...[
    Text('${current.length} gösterge'),
    UranianFormulaPanel(positions:uranianFactorPositions(current),factorLabels:{for(final f in current)f.id.key:f.label}),
   ]
  ]);
 }
}
