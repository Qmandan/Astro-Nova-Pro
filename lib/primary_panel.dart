import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'primary_directions.dart';
import 'dynamic_direction_key.dart';
import 'dart:isolate';
class PrimaryPanel extends StatefulWidget {
 final ChartData chart; final DateTime birth; final double latitude;
 const PrimaryPanel({super.key,required this.chart,required this.birth,required this.latitude});
 @override State<PrimaryPanel> createState()=>_PrimaryPanelState();
}
class _PrimaryPanelState extends State<PrimaryPanel>{
 DirectionKey timeKey=DirectionKey.naibod; double customRate=1.0; bool converse=true; double limit=100; bool useLatitude=true; bool includeAspects=true; bool mundane=false; MundaneMethod method=MundaneMethod.semiArc;
 SolarDirectionKey? solarKey; bool loadingSolar=false; String solarError='';
 Future<void> loadSolar() async {
  final birth=widget.birth, settings=widget.chart.settings;
  setState((){loadingSolar=true;solarError='';});
  try {
   final values=await Isolate.run((){final engine=Ephemeris();return List.generate(121,(i)=>engine.solarRa(birth.add(Duration(days:i)),settings));});
   final key=SolarDirectionKey(values);
   if(mounted)setState(()=>solarKey=key);
  }catch(e){if(mounted)setState(()=>solarError='$e');}
  finally{if(mounted)setState(()=>loadingSolar=false);}
 }
 @override Widget build(BuildContext context){
 final t=(widget.birth.millisecondsSinceEpoch/86400000+2440587.5-2451545)/36525;
 final e=23.439291111-0.013004167*t-0.000000164*t*t+0.000000504*t*t*t;
 final dynamic=solarKey!=null; final effectiveKey=dynamic?DirectionKey.ptolemy:timeKey; final effectiveLimit=dynamic?360.0:limit;
 final result=mundane?mundaneConjunctions(widget.chart,e,widget.latitude,effectiveKey,customRate:customRate,method:method,maxYears:effectiveLimit,converse:converse,aspects:includeAspects?const [0,60,90,120,180]:const [0]):angularDirections(widget.chart,e,widget.latitude,effectiveKey,customRate:customRate,maxYears:effectiveLimit,converse:converse,useLatitude:useLatitude,aspects:includeAspects?const [0,60,90,120,180]:const [0]); final hits=dynamic?result.hits.map((h){final age=solarKey!.age(h.arc);return age==null?null:PrimaryHit(h.body,h.angle,h.arc,age,h.converse);}).whereType<PrimaryHit>().where((h)=>h.years<=limit).toList():result.hits; hits.sort((a,b)=>a.years.compareTo(b.years));
 return ExpansionTile(title:const Text('Primer direksiyonlar • açılar'),children:[const Text('Deneysel: açısal dönüş veya orantılı yarı yay mundane kavuşum. Alternatif daire izdüşümleri deneysel; klasik yöntem eşdeğerliği doğrulanmadı.'),SwitchListTile(title:const Text('Mundane direksiyonları'),value:mundane,onChanged:(v)=>setState(()=>mundane=v)),if(mundane) DropdownButton<MundaneMethod>(value:method,items:MundaneMethod.values.map((m)=>DropdownMenuItem(value:m,child:Text(m.name))).toList(),onChanged:(m)=>setState(()=>method=m!)),OutlinedButton(onPressed:loadingSolar?null:()=>solarKey!=null?setState(()=>solarKey=null):loadSolar(),child:Text(loadingSolar?'Güneş verisi hesaplanıyor…':dynamic?'Sabit anahtara dön':'Gerçek Güneş RA anahtarı (deneysel)')),if(solarError.isNotEmpty)Text(solarError),if(!dynamic)DropdownButton<DirectionKey>(value:timeKey,items:DirectionKey.values.map((k)=>DropdownMenuItem(value:k,child:Text(k.name))).toList(),onChanged:(k)=>setState(()=>timeKey=k!)),if(!dynamic&&timeKey==DirectionKey.custom)...[Text('Özel anahtar: ${customRate.toStringAsFixed(4)}°/yıl'),Slider(value:customRate,min:0.5,max:1.5,divisions:1000,onChanged:(v)=>setState(()=>customRate=v))],if(dynamic)const Text('Gerçek Güneş RA • 1 gün = 1 yıl • günlük doğrusal interpolasyon') else Text('Anahtar: ${directionRate(timeKey,customRate:customRate).toStringAsFixed(6)}°/yıl • Tarihler yaklaşık, UTC'),SwitchListTile(title:const Text('Converse sonuçları dahil et'),value:converse,onChanged:(v)=>setState(()=>converse=v)),SwitchListTile(title:const Text('Kavuşumlarda gezegen enlemi'),value:useLatitude,onChanged:(v)=>setState(()=>useLatitude=v)),SwitchListTile(title:Text(mundane?'Mundane aspektler':'Zodyakal aspektler'),value:includeAspects,onChanged:(v)=>setState(()=>includeAspects=v)),if(result.skipped.isNotEmpty) Text('Atlanan kesişimler: ${result.skipped.length}'),Text('Yaş sınırı: ${limit.round()}'),Slider(value:limit,min:10,max:120,divisions:22,onChanged:(v)=>setState(()=>limit=v)),for(final h in hits)ListTile(title:Text('${h.body} → ${h.angle}'),subtitle:Text('${h.converse?"Converse":"Direkt"} • ${h.arc.toStringAsFixed(4)}° • ${directionDate(widget.birth,h.years).toIso8601String().substring(0,10)}'),trailing:Text('${h.years.toStringAsFixed(2)} yaş'))]);
 }
}
