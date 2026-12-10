import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
 CustomLotsPanel(chart:widget.chart,day:day),
 Text('Motor: ${widget.chart.settings.mode.name} • Zodyak: ${widget.chart.settings.ayanamsa?.name??"Tropikal"}. Desteklenmeyen cisimler hata olarak gösterilir.'),
 TextField(controller:path,decoration:const InputDecoration(labelText:'Yerel efemeris klasörü yolu')),
 FilledButton(onPressed:(){setState((){result=null;error='';try{final s=widget.chart.settings; if(path.text.trim().isEmpty&&s.mode!=EphemerisMode.moshier)throw FormatException('Efemeris klasörü gerekli.');result=calculateExtra(widget.utc,path.text.trim(),settings:EngineSettings(mode:s.mode,path:path.text.trim(),jplFile:s.jplFile,ayanamsa:s.ayanamsa,nodeMode:s.nodeMode));}catch(e){error=e.toString();}});},child:const Text('Ek gök cisimlerini hesapla')),
 Text(error),if(result!=null)...[for(final e in result!.positions.entries)ListTile(title:Text(e.key),subtitle:Text('Ev ${houseOf(e.value,widget.chart.houses)}'),trailing:Text(degree(e.value))),for(final e in result!.errors.entries)ListTile(title:Text(e.key),subtitle:Text(e.value))]
 ]);
}

class CustomLotsPanel extends StatefulWidget {
 final ChartData chart;
 final bool day;
 const CustomLotsPanel({super.key,required this.chart,required this.day});
 @override State<CustomLotsPanel> createState()=>_CustomLotsPanelState();
}
class _CustomLotsPanelState extends State<CustomLotsPanel>{
 final _items=<Map<String,dynamic>>[];
 bool _ready=false;
 String _query=''; bool _onlyFavorites=false;
 final _favorites=<String>{};
 static const _builtins=<String,LotFormula>{'Şans Noktası':LotFormula('ASC','Ay','Güneş'),'Ruh Noktası':LotFormula('ASC','Güneş','Ay')};
 bool _matches(String name)=>name.toLowerCase().contains(_query.toLowerCase());
 Future<void> _favorite(String name) async{
  final next=Set<String>.of(_favorites); if(!next.add(name))next.remove(name);
  try{final p=await SharedPreferences.getInstance();if(!await p.setStringList('lot_favorites_v1',next.toList()))throw StateError('Kayıt başarısız');if(mounted)setState(()=>_favorites..clear()..addAll(next));}catch(e){if(mounted)setState(()=>_error=e.toString());}
 }
 Widget _star(String name)=>IconButton(tooltip:'Favori',onPressed:_ready?()=>_favorite(name):null,icon:Icon(_favorites.contains(name)?Icons.star:Icons.star_border));
 String _error='';
 static const _key='custom_lots_v1';
 @override void initState(){super.initState();_load();}
 Future<void> _load() async{
  try{
   final prefs=await SharedPreferences.getInstance();
   final raw=prefs.getString(_key);
   final loaded=raw==null?<Map<String,dynamic>>[]:(jsonDecode(raw) as List).map((x)=>Map<String,dynamic>.from(x as Map)).toList();
   if(mounted)setState((){_items.addAll(loaded);_favorites.addAll(prefs.getStringList('lot_favorites_v1')??[]);_ready=true;});
  }catch(e){if(mounted)setState(()=>_error='Formüller okunamadı: $e');}
 }
 Future<void> _save(List<Map<String,dynamic>> next) async{
  setState(()=>_ready=false);
  try{
   final prefs=await SharedPreferences.getInstance();
   if(!await prefs.setString(_key,jsonEncode(next)))throw StateError('Kayıt başarısız');
   if(mounted)setState((){_items..clear()..addAll(next);_error='';});
  }catch(e){if(mounted)setState(()=>_error='Formüller kaydedilemedi: $e');}
  finally{if(mounted)setState(()=>_ready=true);}
 }
 Future<void> _edit([int? index]) async{
  final old=index==null?null:_items[index];
  final keys=<String>{...lotComponents(widget.chart).keys,if(old!=null)...[old['a'] as String,old['b'] as String,old['c'] as String]}.toList();
  if(keys.isEmpty)return;
  String name=old?['name'] as String? ?? '';
  String pick(String key,String fallback){
   final v=old?[key] as String? ?? fallback;
   return keys.contains(v)?v:keys.first;
  }
  String a=pick('a','ASC'),b=pick('b','Ay'),c=pick('c','Güneş');
  bool reverse=old?['reverse'] as bool? ?? true;
  final item=await showDialog<Map<String,dynamic>>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,change){
   Widget field(String label,String value,ValueChanged<String> setter)=>DropdownButtonFormField<String>(value:value,isExpanded:true,decoration:InputDecoration(labelText:label),items:keys.map((k)=>DropdownMenuItem(value:k,child:Text(k))).toList(),onChanged:(v){if(v!=null)change(()=>setter(v));});
   return AlertDialog(title:Text(index==null?'Özel Arap noktası oluştur':'Formülü düzenle'),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    TextFormField(initialValue:name,decoration:const InputDecoration(labelText:'Nokta adı'),onChanged:(v)=>change(()=>name=v)),
    field('A',a,(v)=>a=v),field('+ B',b,(v)=>b=v),field('− C',c,(v)=>c=v),
    SwitchListTile(title:const Text('Gece formülünü tersine çevir'),value:reverse,onChanged:(v)=>change(()=>reverse=v)),
    Text('Gündüz: $a + $b − $c'),
    Text('Gece: $a + ${reverse?c:b} − ${reverse?b:c}'),
   ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('İptal')),FilledButton(onPressed:name.trim().isEmpty||_builtins.containsKey(name.trim())||_items.asMap().entries.any((e)=>e.key!=index&&e.value['name']==name.trim())?null:()=>Navigator.pop(ctx,{'name':name.trim(),'a':a,'b':b,'c':c,'reverse':reverse}),child:const Text('Kaydet'))]);
  }));
  if(item==null||!mounted)return;
  final next=List<Map<String,dynamic>>.of(_items);
  if(index==null){next.add(item);}else{next[index]=item;}
  await _save(next);
 }
 Widget _tile(int i){
  final item=_items[i];
  String output;
  try{
   final value=LotFormula(item['a'] as String,item['b'] as String,item['c'] as String,reverseAtNight:item['reverse'] as bool).calculate(widget.chart,day:widget.day);
   output='${degree(value)} • Ev ${houseOf(value,widget.chart.houses)}';
  }catch(e){output='Hesaplanamadı: $e';}
  return ListTile(title:Text(item['name'] as String),subtitle:Text("$output\n${item['a']} + ${item['b']} − ${item['c']}"),trailing:Row(mainAxisSize:MainAxisSize.min,children:[
   _star(item['name'] as String),
   IconButton(tooltip:'Düzenle',onPressed:_ready?()=>_edit(i):null,icon:const Icon(Icons.edit)),
   IconButton(tooltip:'Sil',onPressed:_ready?() async{
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Formül silinsin mi?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('İptal')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Sil'))]));
    if(yes==true&&mounted){final next=List<Map<String,dynamic>>.of(_items)..removeAt(i);await _save(next);}
   }:null,icon:const Icon(Icons.delete_outline)),
  ]));
 }
 Widget _builtin(String name,LotFormula formula){
  String output;
  try{final v=formula.calculate(widget.chart,day:widget.day);output='${degree(v)} • Ev ${houseOf(v,widget.chart.houses)}';}catch(e){output='Hesaplanamadı: $e';}
  return ListTile(title:Text(name),subtitle:Text(output),trailing:_star(name));
 }
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Özel Arap noktaları'),children:[
  if(_error.isNotEmpty)Text(_error),
  FilledButton(onPressed:_ready?()=>_edit():null,child:const Text('Yeni formül oluştur')),
  TextField(decoration:const InputDecoration(labelText:'Arap noktası ara'),onChanged:(v)=>setState(()=>_query=v)),
  SwitchListTile(title:const Text('Yalnızca favoriler'),value:_onlyFavorites,onChanged:(v)=>setState(()=>_onlyFavorites=v)),
  const ListTile(title:Text('Hazır noktalar')),
  for(final e in _builtins.entries)if(_matches(e.key)&&(!_onlyFavorites||_favorites.contains(e.key)))_builtin(e.key,e.value),
  const ListTile(title:Text('Özel noktalar')),
  for(var i=0;i<_items.length;i++)if(_matches(_items[i]['name'] as String)&&(!_onlyFavorites||_favorites.contains(_items[i]['name'])))_tile(i),
 ]);
}
