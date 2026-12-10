import 'package:flutter/material.dart';
import 'catalog_engine.dart';
import 'stellar_analysis.dart';
class StellarPanel extends StatefulWidget {
 final CatalogReport report;final DateTime utc;final double latitude;final String path;
 const StellarPanel({super.key,required this.report,required this.utc,required this.latitude,required this.path});
 @override State<StellarPanel> createState()=>_StellarPanelState();
}
class _StellarPanelState extends State<StellarPanel>{
 double orb=1,minutes=4;List<Equatorial>? natal;String error='';final mags=<String,String>{};
 @override Widget build(BuildContext context)=>ExpansionTile(title:const Text('Deklinasyon ve geometrik paran analizi'),children:[
 const Text('Doğum anındaki sabit RA/deklinasyon; geometrik ufuk, kırılma yok. LST yerel yıldız zamanıdır, sivil saat değildir.'),
 Text('Deklinasyon orb: ${orb.toStringAsFixed(2)}°'),Slider(value:orb,min:0,max:3,divisions:12,onChanged:(v)=>setState(()=>orb=v)),
 Text('Paran toleransı: ${minutes.toStringAsFixed(1)} yıldız dakikası'),Slider(value:minutes,min:0,max:20,divisions:40,onChanged:(v)=>setState(()=>minutes=v)),
 FilledButton(onPressed:(){setState((){error='';natal=null;mags.clear();try{natal=natalEquatorial(widget.utc);for(final p in widget.report.positions.where((p)=>p.entry.number==null)){try{mags[p.entry.key]=starMagnitude(p,widget.path).toStringAsFixed(2);}catch(e){mags[p.entry.key]='Hesaplanamadı: $e';}}}catch(e){error='$e';}});},child:const Text('İleri analiz hesapla')),Text(error),
 if(natal!=null)for(final p in widget.report.positions)ExpansionTile(title:Text(p.entry.name),children:[
 if(p.entry.number==null)Text('Görünür kadir: ${mags[p.entry.key]}'),
 for(final a in angularEvents(Equatorial(p.entry.name,p.ra,p.declination),widget.latitude))Text('${a.angle}: LST ${(a.lst/15).toStringAsFixed(4)} saat'),
 for(final n in natal!)for(final d in declinationAspects(p.declination,n.dec,orb).entries)ListTile(title:Text('${n.name} • ${d.key}'),trailing:Text('${d.value.toStringAsFixed(3)}°')),
 if(p.entry.number==null)for(final n in natal!)for(final a in angularEvents(Equatorial(p.entry.name,p.ra,p.declination),widget.latitude))for(final b in angularEvents(n,widget.latitude))if(siderealMinutes(a.lst,b.lst)<=minutes)ListTile(title:Text('${p.entry.name} ${a.angle} / ${n.name} ${b.angle}'),trailing:Text('${siderealMinutes(a.lst,b.lst).toStringAsFixed(2)} dk')),
 ])]);
}
