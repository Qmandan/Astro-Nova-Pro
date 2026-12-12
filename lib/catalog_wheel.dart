import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'catalog_engine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ephemeris.dart';
import 'analysis.dart';

// Short interpretive summaries, not scientific claims. English is our translation.
const catalogKeywordSources=<int,(String,String,String)>{
 2:('Strateji, diplomasi, çözüm üretme','Strategy, diplomacy, problem solving','§36, s. 102–103'),
 4:('Adanmışlık, odaklanma, içsel dinginlik','Dedication, focus, inner calm','§59, s. 112–113'),
 10:('Hijyen, temizlik, fiziksel bakım','Hygiene, cleanliness, physical care','§27, s. 99'),
 57:('Hafıza, anılar, geçmişi hatırlama','Memory, recollection, remembering the past','§37, s. 103'),
 80:('Arkadaşlık, ortak değerler, yakınlık','Friendship, shared values, affinity','§50, s. 107–108'),
 1181:('Seçim, rekabet, reddedilme','Choice, rivalry, rejection','§35, s. 101–102'),
 1566:('Özgürlük, risk, sınırları aşma','Freedom, risk, crossing limits','§28, s. 99'),
 1:('Bakım, beslenme, yetiştirme','Care, nourishment, nurturing','§11, s. 92–93'),
 3:('Evlilik, ortaklık, ilişkide eşitlik','Marriage, partnership, relationship equality','§23, s. 97–98'),
 6:('Hizmet, destek, uyum','Service, support, adaptation','§21, s. 96–97'),
 16:('İçgörü, hassasiyet, duygusal iyileşme','Insight, sensitivity, emotional healing','§49, s. 107'),
 433:('Aşk, tutku, arzu','Love, passion, desire','§19, s. 96'),
 1221:('Kabullenme, sevgi, kişisel sınırlar','Acceptance, love, personal boundaries','§3, s. 89'),
 2060:('Rehberlik, iyileşme, deneyim','Guidance, healing, experience','§12, s. 93'),
};
class CatalogWheelPanel extends StatefulWidget {
 final ChartData chart; final CatalogReport report; final double starOrb, asteroidOrb;
 const CatalogWheelPanel({super.key,required this.chart,required this.report,required this.starOrb,required this.asteroidOrb});
 @override State<CatalogWheelPanel> createState()=>_CatalogWheelPanelState();
}
class _CatalogWheelPanelState extends State<CatalogWheelPanel>{
 bool stars=true,asteroids=true,lines=true; final hidden=<String>{};
 Future<void> info(CatalogPosition p)=>showFactorInfo(context,p.entry.key,p.entry.name,
 "${p.entry.number==null?'Sabit yıldız • ${p.entry.query}':'Asteroit / küçük gezegen No: ${p.entry.number}'}\nNatal • ${degree(p.longitude)} • ${p.backend}",number:p.entry.number);

 @override Widget build(BuildContext context){
 final visible=widget.report.positions.where((p)=>!hidden.contains(p.entry.key)&&(p.entry.number==null?stars:asteroids)).toList();
 final links=<Aspect>[];
 final natal=[...widget.chart.planets,Planet('ASC',widget.chart.asc,0),Planet('MC',widget.chart.mc,0)];
 for(var i=0;i<visible.length;i++){
 final p=visible[i],a=Planet(visible[i].entry.name,visible[i].longitude,visible[i].speed);
 final targets=[...natal,if(p.entry.number!=null) ...visible.skip(i+1).where((q)=>q.entry.number!=null).map((q)=>Planet(q.entry.name,q.longitude,q.speed))];
 for(final b in targets){links.addAll(aspects([a,b],{for(final angle in (p.entry.number==null?[0]:[0,60,90,120,180]))angle:p.entry.number==null?widget.starOrb:widget.asteroidOrb}));}}
 links.sort((a,b)=>a.orb.compareTo(b.orb));
 return ExpansionTile(title:const Text('Asteroid ve yıldız haritası'),children:[
 SwitchListTile(title:const Text('Asteroidler'),value:asteroids,onChanged:(v)=>setState(()=>asteroids=v)),
 SwitchListTile(title:const Text('Sabit yıldızlar'),value:stars,onChanged:(v)=>setState(()=>stars=v)),
 SwitchListTile(title:const Text('Açı çizgileri'),value:lines,onChanged:(v)=>setState(()=>lines=v)),
 Text('${visible.length} gösterge • ${links.length} açı'),
 SizedBox(height:380,child:InteractiveViewer(maxScale:5,child:LayoutBuilder(builder:(context,box){
 final painter=CatalogWheelPainter(widget.chart,visible,lines?links:[]);
 return GestureDetector(behavior:HitTestBehavior.opaque,onTapUp:(event) async {
 final hits=painter.hitTestMarkers(event.localPosition);
 if(hits.isEmpty)return;
 if(hits.length==1){await info(hits.single);return;}
 final chosen=await showDialog<CatalogPosition>(context:context,builder:(ctx)=>SimpleDialog(title:const Text('Gösterge seç'),children:[for(final p in hits)SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,p),child:Text(p.entry.name))]));
 if(chosen!=null&&mounted)await info(chosen);
 },child:CustomPaint(size:Size(box.maxWidth,box.maxHeight),painter:painter));
 }))),
 const Text('A: asteroid, Y: yıldız. Numaralar aşağıdaki listeye karşılık gelir. Çizgiler gerçek boylamlara bağlıdır.'),
 ExpansionTile(title:const Text('Gösterge görünürlüğü'),children:[for(final p in widget.report.positions)CheckboxListTile(value:!hidden.contains(p.entry.key),title:Text(p.entry.name),onChanged:(v)=>setState((){if(v==true){hidden.remove(p.entry.key);}else{hidden.add(p.entry.key);}}))]),
 ExpansionTile(title:const Text('Harita anahtarı'),children:[for(var i=0;i<visible.length;i++)ListTile(title:Text('${visible[i].entry.number==null?'Y':'A'}${i+1} • ${visible[i].entry.name}'),subtitle:Text(degree(visible[i].longitude)),onTap:()=>info(visible[i]))]),
 ExpansionTile(title:Text('Açı tablosu (${links.length})'),children:[SizedBox(height:300,child:ListView.builder(itemCount:links.length,itemBuilder:(context,i){final a=links[i];return ListTile(title:Text('${a.a.name} – ${a.b.name}'),subtitle:Text('${a.angle}° • ${a.phase}'),trailing:Text('${a.orb.toStringAsFixed(3)}°'));}))])]);
 }
}
class CatalogWheelPainter extends CustomPainter{
 final ChartData chart;final List<CatalogPosition> points;final List<Aspect> links;
 final markerHits=<CatalogPosition,Rect>{};
 final anchorHits=<CatalogPosition,Offset>{};
 List<CatalogPosition> hitTestMarkers(Offset location)=>[
 for(final p in points)
 if((markerHits[p]?.inflate(6).contains(location)??false)||
 (anchorHits[p]!=null&&(anchorHits[p]!-location).distance<=8))p
 ];
 CatalogWheelPainter(this.chart,this.points,this.links);
 @override void paint(Canvas c,Size s){
 final o=s.center(Offset.zero),r=math.min(s.width,s.height)*.46;
 Offset at(double lon,double radius){final t=(180+chart.asc-lon)*math.pi/180;return o+Offset(math.cos(t),math.sin(t))*radius;}
 final stroke=Paint()..color=Colors.white38..style=PaintingStyle.stroke;
 void text(String value,Offset p,Color color,double size){final t=TextPainter(text:TextSpan(text:value,style:TextStyle(color:color,fontSize:size)),textDirection:TextDirection.ltr)..layout();t.paint(c,p-Offset(t.width/2,t.height/2));}
 for(final k in [1.0,.86,.58,.32]){c.drawCircle(o,r*k,stroke);}
 for(var i=0;i<12;i++){c.drawLine(at(i*30,r),at(i*30,r*.86),stroke);text(['♈','♉','♊','♋','♌','♍','♎','♏','♐','♑','♒','♓'][i],at(i*30+15,r*.93),Colors.amber,13);c.drawLine(at(chart.houses[i],r*.86),at(chart.houses[i],r*.32),stroke);}
 for(final a in links){c.drawLine(at(a.a.longitude,r*.32),at(a.b.longitude,r*.32),Paint()..color=(a.angle==90||a.angle==180?Colors.redAccent:Colors.lightBlueAccent).withOpacity(.45));}
 markerHits.clear();anchorHits.clear();
 final occupied=<Rect>[];
 void marker(String label,double lon,Color color,double base,{CatalogPosition? point}){final anchor=at(lon,r*base);if(point!=null)anchorHits[point]=anchor;c.drawCircle(anchor,2,Paint()..color=color);for(var ring=0;ring<4;ring++){for(final shift in [0,5,-5,10,-10,15,-15,20,-20,25,-25]){final p=at(lon+shift,r*(base-ring*.085));final rect=Rect.fromCenter(center:p,width:label.length*6.5+4,height:14);if(occupied.any((x)=>x.overlaps(rect)))continue;occupied.add(rect);if(point!=null)markerHits[point]=rect;c.drawLine(anchor,p,Paint()..color=color.withOpacity(.5));text(label,p,color,10);return;}}}
 for(var i=0;i<chart.planets.length;i++){marker(['☉','☽','☿','♀','♂','♃','♄','♅','♆','♇','☊'][i],chart.planets[i].longitude,Colors.amber,.54);}
 for(var i=0;i<points.length;i++){final p=points[i];marker('${p.entry.number==null?'Y':'A'}${i+1}',p.longitude,p.entry.number==null?Colors.cyanAccent:Colors.pinkAccent,.82,point:p);}
 }
 @override bool shouldRepaint(covariant CatalogWheelPainter old)=>true;
}

Future<void> showFactorInfo(BuildContext context,String identity,String title,String description,{int? number,VoidCallback? reference}) async {
 final prefs=await SharedPreferences.getInstance();
 final key='catalog.info.v1.$identity';
 final notes=TextEditingController(text:prefs.getString('$key.notes')??'');
 final tr=TextEditingController(text:prefs.getString('$key.tr')??'');
 final en=TextEditingController(text:prefs.getString('$key.en')??'');
 try{
 if(!context.mounted)return;
 final route=DialogRoute<bool>(context:context,builder:(ctx)=>AlertDialog(
 title:Text(title),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
 Text(description),
 if(reference!=null)TextButton(onPressed:(){Navigator.pop(ctx,false);reference();},child:const Text('Kardinal referans yap')),
 if(catalogKeywordSources[number] case final source?)...[
 Text('Kaynaklı TR: ${source.$1}'),
 Text('EN (çeviri): ${source.$2}'),
 Text('Uranyen Kitapçık • ${source.$3}'),
 const Text('Astrolojik yorum geleneği; bilimsel öngörü değildir.'),
 ]else const Text('Kaynaklı anahtar kelimeler henüz doğrulanmadı.'),
 TextField(controller:tr,decoration:const InputDecoration(labelText:'Kişisel Türkçe anahtar kelimeler')),
 TextField(controller:en,decoration:const InputDecoration(labelText:'Kişisel İngilizce anahtar kelimeler')),
 TextField(controller:notes,maxLines:3,decoration:const InputDecoration(labelText:'Kişisel notlar'))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Kapat')),TextButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Kaydet'))]));
 final save=await Navigator.of(context).push(route);
 await route.completed;
 if(save==true){
 final ok=await prefs.setString('$key.tr',tr.text)&await prefs.setString('$key.en',en.text)&await prefs.setString('$key.notes',notes.text);
 if(!ok&&context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Notlar tamamen kaydedilemedi')));
 }
 }finally{notes.dispose();tr.dispose();en.dispose();}
 }
