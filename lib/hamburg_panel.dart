import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ephemeris.dart';
import 'ephemeris_store.dart';
import 'hamburg.dart';
import 'midpoints.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
class HamburgPanel extends StatefulWidget {
 final ChartData chart; final DateTime utc;
 const HamburgPanel({super.key,required this.chart,required this.utc});
 @override State<HamburgPanel> createState()=>_HamburgPanelState();
}
class _HamburgPanelState extends State<HamburgPanel>{
 HamburgResult? result; String message=''; double dial=90,orb=1; int target=0;
 int generation=0;
 final selectedHamburg=hamburgNames.toSet();
 final excludedBase=<String>{};
 final selectedAsteroids=<int>{};
 final customAsteroids=<int>{};
 Map<int,String> get availableAsteroids=>{...asteroidNames,for(final n in customAsteroids)n:asteroid(n).name};
 Future<void> addAsteroid() async {String input='';final n=await showDialog<int>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Numarayla asteroit ekle'),content:TextField(keyboardType:TextInputType.number,onChanged:(v)=>input=v,decoration:const InputDecoration(labelText:'Asteroit numarası')),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('İptal')),TextButton(onPressed:(){final value=int.tryParse(input.trim());Navigator.pop(ctx,value??0);},child:const Text('Ekle'))]));if(!mounted||n==null)return;if(n<1||n>1999990000){setState(()=>message='Geçersiz asteroit numarası');return;}changeSelection((){if(!asteroidNames.containsKey(n))customAsteroids.add(n);selectedAsteroids.add(n);asteroidGeneration++;asteroidReport=null;});}
 void removeCustom(int n){changeSelection((){customAsteroids.remove(n);selectedAsteroids.remove(n);asteroidGeneration++;asteroidReport=null;});}
 CatalogReport? asteroidReport;
 int asteroidGeneration=0;
 Future<void> loadAsteroids() async {final request=++asteroidGeneration;final utc=widget.utc;final entries=selectedAsteroids.map(asteroid).toList();try{final dir=await EphemerisStore.directory();final report=calculateCatalog(utc,dir.path,entries);if(mounted&&request==asteroidGeneration)setState((){asteroidReport=report;target=0;});}catch(e){if(mounted&&request==asteroidGeneration)setState(()=>message='Asteroit hesaplama hatası: $e');}}
 void selectAsteroid(int n,bool enabled){changeSelection((){if(enabled){selectedAsteroids.add(n);}else{selectedAsteroids.remove(n);}asteroidGeneration++;asteroidReport=null;});}
 bool selectionReady=false;
 Future<void> pendingSave=Future<void>.value();
 @override void initState(){super.initState();restoreSelection();}
 Future<void> restoreSelection() async {try{final prefs=await SharedPreferences.getInstance();final saved=prefs.getStringList('uranian.hamburg.selection.v1');final excluded=prefs.getStringList('uranian.base.excluded.v1');if(!mounted)return;setState((){excludedBase.clear();excludedBase.addAll(excluded??<String>[]);customAsteroids.clear();customAsteroids.addAll((prefs.getStringList('uranian.custom.asteroids.v1')??<String>[]).map(int.tryParse).whereType<int>().where((n)=>n>=1&&n<=1999990000&&!asteroidNames.containsKey(n)));selectedAsteroids.clear();selectedAsteroids.addAll((prefs.getStringList('uranian.asteroids.v1')??<String>[]).map(int.tryParse).whereType<int>().where(availableAsteroids.containsKey));if(saved!=null){selectedHamburg.clear();selectedHamburg.addAll(saved.where(hamburgNames.contains));}selectionReady=true;target=0;});}catch(e){if(mounted)setState(()=>message='Gösterge seçimi okunamadı: $e');}}
 void changeSelection(void Function() change){setState((){change();target=0;});final snapshot=hamburgNames.where(selectedHamburg.contains).toList();final baseSnapshot=excludedBase.toList();final asteroidSnapshot=selectedAsteroids.map((n)=>'$n').toList();final customSnapshot=customAsteroids.map((n)=>'$n').toList();pendingSave=pendingSave.then((_) async {try{final prefs=await SharedPreferences.getInstance();if(!await prefs.setStringList('uranian.hamburg.selection.v1',snapshot))throw StateError('Kayıt başarısız');if(!await prefs.setStringList('uranian.base.excluded.v1',baseSnapshot))throw StateError('Temel gösterge kaydı başarısız');if(!await prefs.setStringList('uranian.custom.asteroids.v1',customSnapshot))throw StateError('Özel katalog kaydı başarısız');if(!await prefs.setStringList('uranian.asteroids.v1',asteroidSnapshot))throw StateError('Asteroit kaydı başarısız');}catch(e){if(mounted)setState(()=>message='Gösterge seçimi kaydedilemedi: $e');}});}

 @override void didUpdateWidget(covariant HamburgPanel oldWidget){
  super.didUpdateWidget(oldWidget);
  if(oldWidget.utc!=widget.utc||oldWidget.chart!=widget.chart){generation++;asteroidGeneration++;asteroidReport=null;result=null;target=0;message='';}
 }
 Future<void> load() async {final request=++generation;final utc=widget.utc;try{final dir=await EphemerisStore.directory();final r=hamburgPoints(utc,dir.path);if(mounted&&request==generation)setState((){result=r;target=0;message='';});}catch(e){if(mounted&&request==generation)setState(()=>message='$e');}}
 @override Widget build(BuildContext context){
 if(widget.chart.settings.ayanamsa!=null)return const ExpansionTile(title:Text('Hamburg astrolojisi'),children:[ListTile(title:Text('Tropikal harita gerekli'),subtitle:Text('Sidereal Hamburg faktörleri ve Aries referansı doğrulanana kadar bu hesaplama kapalıdır. Koordinat sistemleri karıştırılmaz.'))]);
 if(!selectionReady)return ExpansionTile(title:const Text('Hamburg astrolojisi'),children:[Text(message.isEmpty?'Gösterge seçimleri yükleniyor…':message),if(message.isNotEmpty)TextButton(onPressed:restoreSelection,child:const Text('Tekrar dene'))]);
 final base=[...widget.chart.planets,Planet('Aries',0,0),Planet('ASC',widget.chart.asc,0),Planet('MC',widget.chart.mc,0)];
 final points=[...base.where((p)=>!excludedBase.contains(p.name)),...?(result?.points.where((p)=>selectedHamburg.contains(p.name))),...?(asteroidReport?.positions.where((p)=>selectedAsteroids.contains(p.entry.number)).map((p)=>Planet('${p.entry.name} (${p.entry.number})',p.longitude,p.speed,latitude:p.latitude)))];
 final t=points.isEmpty?null:points[target<points.length?target:0];
 final incomplete=selectedAsteroids.isNotEmpty&&(asteroidReport==null||asteroidReport!.errors.isNotEmpty||asteroidReport!.positions.length!=selectedAsteroids.length);
 final hits=t==null||incomplete?<PlanetPicture>[]:matchingPlanetPictures(points,t,dial,orb);
 return ExpansionTile(title:const Text('Hamburg astrolojisi'),children:[const Text('Varsayımsal göstergeler • Moshier tabanlı ayrı hesaplama • bilimsel gök cismi değildir.'),OutlinedButton(onPressed:load,child:const Text('Sekiz Hamburg göstergesini hesapla')),Text(message),ExpansionTile(title:Text('Asteroitler (${selectedAsteroids.length} seçili)'),children:[OutlinedButton(onPressed:addAsteroid,child:const Text('Numarayla asteroit ekle')),for(final n in customAsteroids)ListTile(title:Text('Özel katalog: $n'),trailing:IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>removeCustom(n))),for(final e in availableAsteroids.entries)CheckboxListTile(title:Text('${e.value} (${e.key})'),value:selectedAsteroids.contains(e.key),onChanged:(v)=>selectAsteroid(e.key,v==true)),OutlinedButton(onPressed:selectedAsteroids.isEmpty?null:loadAsteroids,child:const Text('Seçilen asteroitleri hesapla')),for(final e in asteroidReport?.errors.values??<String>[])Text(e),if(incomplete)const Text('Seçili asteroitlerin tamamı hesaplanmadan denklem sonucu verilmez.')]),ExpansionTile(title:const Text('Temel gezegenler ve kişisel noktalar'),children:[for(final p in base)CheckboxListTile(title:Text(p.name),value:!excludedBase.contains(p.name),onChanged:(v)=>changeSelection((){if(v==true){excludedBase.remove(p.name);}else{excludedBase.add(p.name);}})),TextButton(onPressed:()=>changeSelection(()=>excludedBase.clear()),child:const Text('Tüm temel göstergeleri seç'))]),for(final name in hamburgNames)CheckboxListTile(title:Text(name),value:selectedHamburg.contains(name),onChanged:(v)=>changeSelection((){if(v==true){selectedHamburg.add(name);}else{selectedHamburg.remove(name);}})),Wrap(children:[TextButton(onPressed:()=>changeSelection(()=>selectedHamburg.addAll(hamburgNames)),child:const Text('Varsayılana dön')),TextButton(onPressed:()=>changeSelection(()=>selectedHamburg.clear()),child:const Text('Tümünü kaldır'))]),for(final p in result?.points??<Planet>[])ListTile(title:Text(p.name),trailing:Text('${p.longitude.toStringAsFixed(4)}°')),for(final e in result?.errors.entries??<MapEntry<String,String>>[])Text('${e.key}: ${e.value}'),DropdownButton<double>(value:dial,items:[22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(d)=>setState(()=>dial=d!)),if(points.isEmpty)const Text('Hesaplama için gösterge seçin.'),if(points.isNotEmpty)DropdownButton<int>(value:target<points.length?target:0,items:List.generate(points.length,(i)=>DropdownMenuItem(value:i,child:Text(points[i].name))),onChanged:(i)=>setState(()=>target=i!)),Text('Orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:60,onChanged:(v)=>setState(()=>orb=v)),if(!incomplete)Text('${hits.length} gezegen resmi (ilk 100)'),if(t!=null)for(final p in hits.take(100))ListTile(title:Text('${t.name} = ${p.a.name} + ${p.b.name} − ${p.c.name}'),trailing:Text('${dialDistance(t.longitude,p.longitude,dial).toStringAsFixed(3)}°'))]);
 }
}
