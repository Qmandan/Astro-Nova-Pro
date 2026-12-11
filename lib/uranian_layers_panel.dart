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
import 'uranian_native_contacts.dart';
import 'uranian_formula.dart';
import 'uranian_automatic_contacts.dart';
import 'package:flutter/foundation.dart';

// Top-level worker avoids capturing a State or native library handle.
Future<AutomaticUranianContacts> runUranianScanWorker(DateTime birth,DateTime start,DateTime end,double lat,double lon,String system,EngineSettings settings,String path,UranianFormula formula,String? target,double speed,double acceleration){
 return compute((_) {
  final engine=Predictive(Ephemeris(),lat,lon,system,settings:settings);
  return scanNativeUranianFormula(engine,birth,start,end,path,formula,target,speedBound:speed,accelerationBound:acceleration,budget:20000);
 },0);
}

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
 final excluded=<String>{};
 String search='';
 String baseKey(UranianLayer l,UranianFactorKind k,String n)=>UranianFactorId(l,k,n).key;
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
    excluded.addAll(p.getStringList('uranian.layers.excluded.v1')??<String>[]);
    ready=true;
   });
  }catch(e){if(mounted)setState(()=>error='$e');}
 }
 Future<void> importAsteroids() async {
  String raw='';bool replace=false;
  final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(title:const Text('Asteroit seçim listesi aktar'),content:Column(mainAxisSize:MainAxisSize.min,children:[
   TextField(maxLines:4,onChanged:(v)=>raw=v,decoration:const InputDecoration(hintText:'1, 16, 433, 1181')),
   CheckboxListTile(title:const Text('Mevcut seçimi değiştir'),value:replace,onChanged:(v)=>refresh(()=>replace=v==true))
  ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('İptal')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Aktar'))])));
  if(!mounted||ok!=true)return;
  final tokens=raw.trim().split(RegExp(r'[,;\s]+'));
  final numbers=tokens.map(int.tryParse).toList();
  if(numbers.any((n)=>n==null||n<1||n>1999990000)){setState(()=>error='Geçersiz liste; seçim değiştirilmedi');return;}
  change((){if(replace)asteroids.clear();asteroids.addAll(numbers.whereType<int>());});
 }
 void change(void Function() action){
  setState((){action();factors=null;error='';});
  final h=hamburg.toList(),a=asteroids.map((n)=>'$n').toList(),e=excluded.toList();
  saves=saves.then((_) async {
   try{final p=await SharedPreferences.getInstance();
    if(!await p.setStringList('uranian.layers.hamburg.v1',h)||!await p.setStringList('uranian.layers.asteroids.v1',a)||!await p.setStringList('uranian.layers.excluded.v1',e))throw StateError('Seçimler kaydedilemedi');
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
    final filtered=result.where((f)=>!excluded.contains(f.id.key)).toList();
    if(filtered.isEmpty)throw StateError('En az bir gösterge seçin');
    uranianFactorPositions(filtered);
    setState(()=>factors=filtered);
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
   ExpansionTile(title:const Text('Katmana göre gezegen ve kişisel nokta seçimi'),children:[
    for(final layer in selected)ExpansionTile(title:Text(layer.name),children:[
     for(final entry in [(forbidden: false, kind:UranianFactorKind.personalPoint,name:'ASC'),(forbidden:false,kind:UranianFactorKind.personalPoint,name:'MC'),(forbidden:false,kind:UranianFactorKind.personalPoint,name:'Aries'),for(final p in widget.natal.planets)(forbidden:false,kind:UranianFactorKind.planet,name:p.name)])
      CheckboxListTile(title:Text(entry.name),value:!excluded.contains(baseKey(layer,entry.kind,entry.name)),onChanged:!ready||busy?null:(v)=>change((){final key=baseKey(layer,entry.kind,entry.name);if(v==true){excluded.remove(key);}else{excluded.add(key);}}))
    ])
   ]),
   ExpansionTile(title:Text('Hamburg (${hamburg.length})'),children:[
    for(final n in hamburgNames)CheckboxListTile(title:Text(n),value:hamburg.contains(n),onChanged:!ready||busy?null:(v)=>change((){if(v==true){hamburg.add(n);}else{hamburg.remove(n);}}))
   ]),
   ExpansionTile(title:Text('Asteroitler (${asteroids.length})'),children:[
    Wrap(children:[
     OutlinedButton(onPressed:!ready||busy?null:importAsteroids,child:const Text('Liste aktar')),
     OutlinedButton(onPressed:!ready||busy?null:()=>change(()=>asteroids.clear()),child:const Text('Tüm seçimi kaldır')),
     OutlinedButton(onPressed:!ready||busy?null:()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Seçili asteroit numaraları'),content:SingleChildScrollView(child:SelectableText(asteroids.join(', '))),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Kapat'))])),child:const Text('Listeyi göster'))
    ]),
    TextField(enabled:ready&&!busy,controller:asteroidInput,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Asteroit numarası')),
    OutlinedButton(onPressed:!ready||busy?null:(){final n=int.tryParse(asteroidInput.text.trim());if(n==null||n<1||n>1999990000){setState(()=>error='Geçersiz asteroit numarası');return;}change(()=>asteroids.add(n));asteroidInput.clear();},child:const Text('Ekle')),
    TextField(decoration:const InputDecoration(labelText:'Asteroit ismi veya numarası ara'),onChanged:(v)=>setState(()=>search=v.trim().toLowerCase())),
    for(final n in {...asteroidNames.keys,...asteroids}.where((n)=>'$n'.contains(search)||asteroid(n).name.toLowerCase().contains(search)))CheckboxListTile(title:Text('${asteroid(n).name} ($n)'),value:asteroids.contains(n),onChanged:!ready||busy?null:(v)=>change((){if(v==true){asteroids.add(n);}else{asteroids.remove(n);}}))
   ]),
   OutlinedButton(onPressed:!ready||busy||selected.isEmpty?null:calculate,child:const Text('Katmanları hesapla')),
   if(error.isNotEmpty)Text(error),
   if(current!=null)...[
    Text('${current.length} gösterge'),
    UranianFormulaPanel(positions:uranianFactorPositions(current),factorLabels:{for(final f in current)f.id.key:f.label},scan:(start,end,formula,target,speed,acceleration) async {
     final available=uranianFactorPositions(current);
     if(formula.canonicalTerms.keys.any((id)=>!available.containsKey(id))||(target!=null&&!available.containsKey(target)))throw StateError('Seçili olmayan gösterge');
     final birth=widget.birth.toUtc(),lat=widget.lat,lon=widget.lon,system=widget.system,settings=widget.natal.settings;
     final dir=await EphemerisStore.directory();
     final path=dir.path;
     return runUranianScanWorker(birth,start,end,lat,lon,system,settings,path,formula,target,speed,acceleration);
    }),
   ]
  ]);
 }
}
