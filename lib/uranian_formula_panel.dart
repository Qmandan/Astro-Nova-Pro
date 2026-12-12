import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'uranian_formula.dart';
import 'uranian_presets.dart';
import 'uranian_formula_store.dart';
import 'uranian_automatic_contacts.dart';
import 'uranian_contacts.dart';

class UranianFormulaPanel extends StatefulWidget {
 final Map<String,double> positions;
 final Future<AutomaticUranianContacts> Function(DateTime,DateTime,UranianFormula,String?,double,double)? scan;
 final Map<String,String> factorLabels,legacyIds;
 const UranianFormulaPanel({super.key,required this.positions,this.factorLabels=const {},this.legacyIds=const {},this.scan});
 @override State<UranianFormulaPanel> createState()=>_UranianFormulaPanelState();
}
class _UranianFormulaPanelState extends State<UranianFormulaPanel>{
 final terms=<FormulaTerm>[];
 String name='Özel formül';
 double dial=90,orb=1;
 UranianPreset? preset;
 final presetIds=<String>[];
 List<SavedUranianFormula> saved=[];
 String? editingId;
 bool ready=false,busy=false;
 String storageError='';
 final nameController=TextEditingController(text:'Özel formül');
 final groupController=TextEditingController(text:'Genel');
 String? groupFilter;
 @override void initState(){super.initState();loadLibrary();}
 @override void dispose(){nameController.dispose();groupController.dispose();super.dispose();}
 Future<void> loadLibrary() async {
  try{final records=await UranianFormulaStore.load();if(mounted)setState((){saved=records;ready=true;storageError='';});}
  catch(e){if(mounted)setState(()=>storageError='Kayıt okunamadı: $e');}
 }
 Future<void> persist(List<SavedUranianFormula> next,{String? selected}) async {
  if(!ready||busy)return;
  setState(()=>busy=true);
  try{await UranianFormulaStore.save(next);if(mounted)setState((){saved=next;if(!saved.any((r)=>r.group==groupFilter))groupFilter=null;editingId=selected;storageError='';});}
  catch(e){if(mounted)setState(()=>storageError='Kayıt başarısız: $e');}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Future<void> saveCurrent({bool copy=false}) async {
  if(!ready||busy)return;
  try{
   var id=editingId;
   if(copy||id==null){var n=DateTime.now().microsecondsSinceEpoch;while(saved.any((r)=>r.id=='$n')){n++;}id='$n';}
   final record=SavedUranianFormula(id:id!,name:name,group:groupController.text.trim(),dial:dial,orb:orb,preset:preset,factors:preset==null?[]:presetIds,terms:preset==null?terms:[]);
   final next=[...saved.where((r)=>r.id!=id),record];
   await persist(next,selected:id);
  }catch(e){if(mounted)setState(()=>storageError='Geçersiz formül: $e');}
 }
 String label(String id)=>widget.factorLabels[id]??id;
 String migrate(String id)=>widget.legacyIds[id]??id;
 void openRecord(SavedUranianFormula r){setState((){editingId=r.id;name=r.name;nameController.text=name;groupController.text=r.group;dial=r.dial;orb=r.orb;preset=r.preset;terms..clear()..addAll(r.terms.map((t)=>FormulaTerm(migrate(t.factorId),t.coefficient)));presetIds..clear()..addAll(r.factors.map(migrate));});}
 Future<void> exportLibrary() async {
  final raw=UranianFormulaStore.encode(saved);
  await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Formül yedeği'),content:SingleChildScrollView(child:SelectableText(raw)),actions:[
   TextButton(onPressed:() async {await Clipboard.setData(ClipboardData(text:raw));if(ctx.mounted)Navigator.pop(ctx);},child:const Text('Kopyala')),
   TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Kapat'))
  ]));
 }
 Future<void> importLibrary() async {
  String raw='';
  final input=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Formül yedeğini içe aktar'),content:TextField(maxLines:8,onChanged:(v)=>raw=v,decoration:const InputDecoration(hintText:'JSON yedeğini yapıştırın')),actions:[
   TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('İptal')),
   TextButton(onPressed:()=>Navigator.pop(ctx,raw),child:const Text('Kontrol et'))
  ]));
  if(!mounted||input==null||busy)return;
  try{
   final next=UranianFormulaStore.merge(saved,input);
   final count=next.length-saved.length;
   final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text('$count yeni formül eklenecek'),content:const Text('Mevcut kayıtlar korunacak.'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('İptal')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Birleştir'))]));
   if(mounted&&ok==true)await persist(next,selected:editingId);
  }catch(e){if(mounted)setState(()=>storageError='Yedek okunamadı: $e');}
 }
 Widget library()=>ExpansionTile(title:Text('Kayıtlı formüller (${saved.length})'),children:[
  if(storageError.isNotEmpty)Text(storageError),
  if(!ready)TextButton(onPressed:loadLibrary,child:const Text('Kayıtları yükle')),
  if(ready)TextField(controller:groupController,decoration:const InputDecoration(labelText:'Formül grubu (yeni veya mevcut)')),
  if(ready)DropdownButton<String>(isExpanded:true,value:groupFilter,hint:const Text('Tüm gruplar'),items:(saved.map((r)=>r.group).toSet().toList()..sort()).map((g)=>DropdownMenuItem(value:g,child:Text(g))).toList(),onChanged:(g)=>setState(()=>groupFilter=g)),
  if(groupFilter!=null)TextButton(onPressed:()=>setState(()=>groupFilter=null),child:const Text('Tüm grupları göster')),
  if(ready)Wrap(children:[
   TextButton(onPressed:busy?null:exportLibrary,child:const Text('Yedekle')),
   TextButton(onPressed:busy?null:importLibrary,child:const Text('İçe aktar')),
   TextButton(onPressed:busy?null:()=>saveCurrent(),child:const Text('Kaydet')),
   TextButton(onPressed:busy?null:()=>saveCurrent(copy:true),child:const Text('Yeni kopya kaydet')),
   TextButton(onPressed:busy?null:()=>setState(()=>editingId=null),child:const Text('Yeni kayıt olarak düzenle'))
  ]),
  for(final r in saved.where((r)=>groupFilter==null||r.group==groupFilter))ListTile(title:Text(r.name),subtitle:Text('${r.group} • ${r.dial}° • orb ${r.orb}°'),selected:editingId==r.id,onTap:busy?null:()=>openRecord(r),trailing:IconButton(icon:const Icon(Icons.delete_outline),tooltip:'Sil',onPressed:busy?null:() async {
   final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:Text('${r.name} silinsin mi?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('İptal')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Sil'))]));
   if(mounted&&ok==true)await persist(saved.where((x)=>x.id!=r.id).toList(),selected:editingId==r.id?null:editingId);
  }))
 ]);


 Future<void> scanDates(UranianFormula formula,String? target,{double displayScale=1}) async {
  final run=widget.scan;
  if(run==null)return;
  final now=DateTime.now().toUtc();
  var start=DateTime.utc(now.year,now.month,now.day),end=start.add(const Duration(days:1));
  String speed='100',acceleration='100';
  final ok=await showDialog<bool>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(
   title:const Text('Temas tarih aralığı (UTC)'),
   content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
    for(final isStart in [true,false]) TextButton(onPressed:() async {
     final old=isStart?start:end;
     final d=await showDatePicker(context:ctx,initialDate:old,firstDate:DateTime(1800),lastDate:DateTime(2200));
     if(d==null||!ctx.mounted)return;
     refresh((){final utc=DateTime.utc(d.year,d.month,d.day);if(isStart){start=utc;}else{end=utc;}});
    },child:Text('${isStart?"Başlangıç":"Bitiş"}: ${(isStart?start:end).toIso8601String().substring(0,10)}')),
    TextFormField(initialValue:speed,onChanged:(v)=>speed=v,decoration:const InputDecoration(labelText:'Denklem hız sınırı (°/gün)')),
    TextFormField(initialValue:acceleration,onChanged:(v)=>acceleration=v,decoration:const InputDecoration(labelText:'Denklem ivme sınırı (°/gün²)')),
    const Text('Deneysel sayısal tarama; sınırlar doğrulanmış değildir. Sonuçların eksiksizliği garanti edilmez.')
   ])),
   actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('İptal')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Tara'))]
  )));
  if(!mounted||ok!=true)return;
  setState(()=>busy=true);
  try{
   final v=double.parse(speed),a=double.parse(acceleration);
   if(!v.isFinite||!a.isFinite||v<=0||a<=0||!end.isAfter(start)||end.difference(start)>const Duration(days:366))throw ArgumentError('Geçersiz tarama ayarları (en fazla 366 gün)');
   final result=await run(start,end,formula,target,v,a);
   if(!mounted)return;
   await showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:Text('${result.contacts.length} temas'),content:SizedBox(width:400,height:400,child:ListView(children:[
    Text('Eksiksizlik doğrulanmadı. Belirsiz bölge: ${result.uncertaintyRegions.length}'),
    for(final c in result.contacts)ListTile(title:Text(c.utc.toIso8601String()),subtitle:Text(const {UranianContactKind.exact:'Kesin açı',UranianContactKind.ingress:'Orb giriş',UranianContactKind.egress:'Orb çıkış',UranianContactKind.tangent:'Teğet',UranianContactKind.boundary:'Tarama sınırı'}[c.kind]!),trailing:Text('${((((c.level+formula.dial/2)%formula.dial)-formula.dial/2).abs()/displayScale).toStringAsFixed(4)}°')),
    for(final r in result.uncertaintyRegions)Text('${r.$1} – ${r.$2}')
   ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Kapat'))]));
  }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Tarama başarısız: $e')));}
  finally{if(mounted)setState(()=>busy=false);}
 }
 Widget orbProfiles({required bool midpoint})=>Wrap(spacing:8,children:[
  if(midpoint)ActionChip(label:const Text('Ebertin 1,5°'),onPressed:()=>setState(()=>orb=1.5)),
  ActionChip(label:Text(midpoint?'Niggemann natal 1°':'Niggemann natal 2°'),onPressed:()=>setState(()=>orb=midpoint?1:2)),
  ActionChip(label:Text(midpoint?'Niggemann progres 1,5′':'Niggemann progres 3′'),onPressed:()=>setState(()=>orb=midpoint?0.025:0.05)),
 ]);
 static const labels={UranianPreset.contact:'A = B',UranianPreset.midpointContact:'A = B/C',UranianPreset.midpointPair:'A/B = C/D',UranianPreset.equalSums:'A + B = C + D',UranianPreset.equalDifferences:'A − B = C − D',UranianPreset.planetPicture:'A + B − C = D',UranianPreset.reflection:'2A − B = C'};
 double midpointPresetScale(UranianPreset p)=>p==UranianPreset.midpointContact||p==UranianPreset.midpointPair?2:1;
 int arity(UranianPreset p)=>p==UranianPreset.contact?2:p==UranianPreset.midpointContact||p==UranianPreset.reflection?3:4;
 @override Widget build(BuildContext context){
  final ids=widget.positions.keys.toList()..sort();
  if(preset!=null){
   String status;
   try{
    final p=preset!;
    final f=buildUranianPreset(p,presetIds,dial:dial,orb:orb);
    final distance=f.distance(widget.positions,0);
    final midpoint=p==UranianPreset.midpointContact||p==UranianPreset.midpointPair;
    status='${f.matches(widget.positions,0)?"Temas var":"Temas yok"} • Orb: ${(midpoint?distance/2:distance).toStringAsFixed(4)}°';
   }catch(e){status='Hesaplanamadı: $e';}
   return ExpansionTile(title:const Text('Özel Uranyen formül'),children:[
    library(),
    TextField(controller:nameController,decoration:const InputDecoration(labelText:'Formül adı'),onChanged:(v)=>setState(()=>name=v)),
    TextButton(onPressed:()=>setState(()=>preset=null),child:const Text('Özel formüle dön')),
    DropdownButton<UranianPreset>(value:preset,items:UranianPreset.values.map((p)=>DropdownMenuItem(value:p,child:Text(labels[p]!))).toList(),onChanged:ids.isEmpty?null:(p)=>setState((){preset=p; presetIds..clear()..addAll(List.generate(arity(p!),(i)=>ids[i%ids.length]));})),
    for(var i=0;i<presetIds.length;i++)ListTile(title:Text(String.fromCharCode(65+i)),trailing:DropdownButton<String>(value:ids.contains(presetIds[i])?presetIds[i]:null,hint:Text(label(presetIds[i])),items:ids.map((id)=>DropdownMenuItem(value:id,child:Text(label(id)))).toList(),onChanged:(v)=>setState(()=>presetIds[i]=v!))),
    DropdownButton<double>(value:dial,items:[11.25,22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(d)=>setState(()=>dial=d!)),
    Text('Orb: ${orb.toStringAsFixed(3)}°'),Slider(value:orb,min:0,max:3,divisions:120,onChanged:(v)=>setState(()=>orb=v)),
    if(preset==UranianPreset.midpointContact||preset==UranianPreset.midpointPair||preset==UranianPreset.equalSums||preset==UranianPreset.planetPicture)orbProfiles(midpoint:midpointPresetScale(preset!)==2),
    const Text('Kaynak örnekleri; yöntem ve harita türüne göre seçin.'),
    Text(status),
    if(widget.scan!=null)OutlinedButton(onPressed:busy?null:() async {try{await scanDates(buildUranianPreset(preset!,presetIds,dial:dial,orb:orb),null,displayScale:midpointPresetScale(preset!));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e')));}},child:const Text('Tarih aralığında tara'))
   ]);
  }
  UranianFormula? formula;
  String result='';
  try{
   formula=UranianFormula(name,terms,dial:dial,orb:orb);
   result='Hassas nokta: ${formula.longitude(widget.positions).toStringAsFixed(6)}°';
  }catch(e){formula=null;result=terms.isEmpty?'Gösterge ekleyin.':'$e';}
  return ExpansionTile(title:const Text('Özel Uranyen formül'),children:[
   TextButton(onPressed:ids.isEmpty?null:()=>setState((){preset=UranianPreset.contact;presetIds..clear()..addAll([ids.first,ids.length>1?ids[1]:ids.first]);}),child:const Text('Hazır formüller')),
   library(),
   TextField(controller:nameController,decoration:const InputDecoration(labelText:'Formül adı'),onChanged:(v)=>setState(()=>name=v)),
   for(var i=0;i<terms.length;i++)Row(children:[
    DropdownButton<int>(value:terms[i].coefficient,items:[for(var n=-100;n<=100;n++)if(n!=0)n].map((n)=>DropdownMenuItem(value:n,child:Text(n>0?'+$n':'$n'))).toList(),onChanged:(v)=>setState(()=>terms[i]=FormulaTerm(terms[i].factorId,v!))),
    Expanded(child:DropdownButton<String>(isExpanded:true,value:ids.contains(terms[i].factorId)?terms[i].factorId:null,hint:Text(label(terms[i].factorId)),items:ids.map((id)=>DropdownMenuItem(value:id,child:Text(label(id)))).toList(),onChanged:(v)=>setState(()=>terms[i]=FormulaTerm(v!,terms[i].coefficient)))),
    IconButton(tooltip:'Terimi kaldır',onPressed:()=>setState(()=>terms.removeAt(i)),icon:const Icon(Icons.remove_circle_outline))
   ]),
   TextButton(onPressed:ids.isEmpty?null:()=>setState(()=>terms.add(FormulaTerm(ids.first,1))),child:const Text('Gösterge ekle')),
   DropdownButton<double>(value:dial,items:[11.25,22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(v)=>setState(()=>dial=v!)),
   Text('Orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:60,onChanged:(v)=>setState(()=>orb=v)),
   Text(result),
   if(formula!=null&&terms.every((t)=>widget.positions.containsKey(t.factorId)))...[
    const Text('Seçili göstergelerle temaslar'),
    if(widget.scan!=null)for(final id in ids.where((id)=>!formula!.canonicalTerms.containsKey(id)))TextButton(onPressed:busy?null:()=>scanDates(formula!,id),child:Text('${label(id)} ile tarih aralığında tara')),
    for(final id in ids.where((id)=>widget.positions[id]!.isFinite&&!formula!.canonicalTerms.containsKey(id)))
     if(formula!.matches(widget.positions,widget.positions[id]!))ListTile(title:Text(label(id)),trailing:Text('${formula.distance(widget.positions,widget.positions[id]!).toStringAsFixed(4)}°'))
   ]
  ]);
 }
}
