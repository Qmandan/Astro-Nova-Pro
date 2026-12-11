import 'package:flutter/material.dart';
import 'uranian_formula.dart';
import 'uranian_presets.dart';

class UranianFormulaPanel extends StatefulWidget {
 final Map<String,double> positions;
 const UranianFormulaPanel({super.key,required this.positions});
 @override State<UranianFormulaPanel> createState()=>_UranianFormulaPanelState();
}
class _UranianFormulaPanelState extends State<UranianFormulaPanel>{
 final terms=<FormulaTerm>[];
 String name='Özel formül';
 double dial=90,orb=1;
 UranianPreset? preset;
 final presetIds=<String>[];
 static const labels={UranianPreset.contact:'A = B',UranianPreset.midpointContact:'A = B/C',UranianPreset.midpointPair:'A/B = C/D',UranianPreset.equalSums:'A + B = C + D',UranianPreset.equalDifferences:'A − B = C − D',UranianPreset.planetPicture:'A + B − C = D',UranianPreset.reflection:'2A − B = C'};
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
    TextButton(onPressed:()=>setState(()=>preset=null),child:const Text('Özel formüle dön')),
    DropdownButton<UranianPreset>(value:preset,items:UranianPreset.values.map((p)=>DropdownMenuItem(value:p,child:Text(labels[p]!))).toList(),onChanged:ids.isEmpty?null:(p)=>setState((){preset=p; presetIds..clear()..addAll(List.generate(arity(p!),(i)=>ids[i%ids.length]));})),
    for(var i=0;i<presetIds.length;i++)ListTile(title:Text(String.fromCharCode(65+i)),trailing:DropdownButton<String>(value:ids.contains(presetIds[i])?presetIds[i]:null,hint:Text(presetIds[i]),items:ids.map((id)=>DropdownMenuItem(value:id,child:Text(id))).toList(),onChanged:(v)=>setState(()=>presetIds[i]=v!))),
    DropdownButton<double>(value:dial,items:[22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(d)=>setState(()=>dial=d!)),
    Text('Orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:60,onChanged:(v)=>setState(()=>orb=v)),
    Text(status)
   ]);
  }
  UranianFormula? formula;
  String result='';
  try{
   formula=UranianFormula(name,terms,dial:dial,orb:orb);
   result='Hassas nokta: ${formula.longitude(widget.positions).toStringAsFixed(6)}°';
  }catch(e){result=terms.isEmpty?'Gösterge ekleyin.':'$e';}
  return ExpansionTile(title:const Text('Özel Uranyen formül'),children:[
   TextButton(onPressed:ids.isEmpty?null:()=>setState((){preset=UranianPreset.contact;presetIds..clear()..addAll([ids.first,ids.length>1?ids[1]:ids.first]);}),child:const Text('Hazır formüller')),
   TextFormField(initialValue:name,decoration:const InputDecoration(labelText:'Formül adı'),onChanged:(v)=>setState(()=>name=v)),
   for(var i=0;i<terms.length;i++)Row(children:[
    DropdownButton<int>(value:terms[i].coefficient,items:[-3,-2,-1,1,2,3].map((n)=>DropdownMenuItem(value:n,child:Text(n>0?'+$n':'$n'))).toList(),onChanged:(v)=>setState(()=>terms[i]=FormulaTerm(terms[i].factorId,v!))),
    Expanded(child:DropdownButton<String>(isExpanded:true,value:ids.contains(terms[i].factorId)?terms[i].factorId:null,hint:Text(terms[i].factorId),items:ids.map((id)=>DropdownMenuItem(value:id,child:Text(id))).toList(),onChanged:(v)=>setState(()=>terms[i]=FormulaTerm(v!,terms[i].coefficient)))),
    IconButton(tooltip:'Terimi kaldır',onPressed:()=>setState(()=>terms.removeAt(i)),icon:const Icon(Icons.remove_circle_outline))
   ]),
   TextButton(onPressed:ids.isEmpty?null:()=>setState(()=>terms.add(FormulaTerm(ids.first,1))),child:const Text('Gösterge ekle')),
   DropdownButton<double>(value:dial,items:[22.5,45.0,90.0,180.0,360.0].map((d)=>DropdownMenuItem(value:d,child:Text('$d°'))).toList(),onChanged:(v)=>setState(()=>dial=v!)),
   Text('Orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:60,onChanged:(v)=>setState(()=>orb=v)),
   Text(result),
   if(formula!=null&&terms.every((t)=>widget.positions.containsKey(t.factorId)))...[
    const Text('Seçili göstergelerle temaslar'),
    for(final id in ids.where((id)=>!formula!.canonicalTerms.containsKey(id)))
     if(formula!.matches(widget.positions,widget.positions[id]!))ListTile(title:Text(id),trailing:Text('${formula.distance(widget.positions,widget.positions[id]!).toStringAsFixed(4)}°'))
   ]
  ]);
 }
}
