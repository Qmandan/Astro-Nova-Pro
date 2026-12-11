import 'package:flutter/material.dart';
import 'uranian_formula.dart';

class UranianFormulaPanel extends StatefulWidget {
 final Map<String,double> positions;
 const UranianFormulaPanel({super.key,required this.positions});
 @override State<UranianFormulaPanel> createState()=>_UranianFormulaPanelState();
}
class _UranianFormulaPanelState extends State<UranianFormulaPanel>{
 final terms=<FormulaTerm>[];
 String name='Özel formül';
 double dial=90,orb=1;
 @override Widget build(BuildContext context){
  final ids=widget.positions.keys.toList()..sort();
  UranianFormula? formula;
  String result='';
  try{
   formula=UranianFormula(name,terms,dial:dial,orb:orb);
   result='Hassas nokta: ${formula.longitude(widget.positions).toStringAsFixed(6)}°';
  }catch(e){result=terms.isEmpty?'Gösterge ekleyin.':'$e';}
  return ExpansionTile(title:const Text('Özel Uranyen formül'),children:[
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
