import 'predictive.dart';
import 'uranian_factor.dart';
import 'uranian_equation_speed.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
import 'hamburg.dart';

/// Returns calendar-day derivatives for explicitly requested factors.
/// Moving angles are deliberately rejected until their derivative is audited.
Map<String,double> nativeUranianSpeeds(Predictive engine,DateTime birth,DateTime target,Iterable<UranianFactorId> ids,String path){
 if(!birth.isUtc||!target.isUtc||target.isBefore(birth)||engine.settings.ayanamsa!=null)throw ArgumentError('Geçersiz tarih veya zodyak');
 final out=<String,double>{};
 final requested=ids.toList();
 for(final layer in UranianLayer.values){
  final selected=requested.where((id)=>id.layer==layer).toList();
  if(selected.isEmpty)continue;
  final epoch=layer==UranianLayer.transit?target:engine.progressedTime(birth,target);
  final moving=layer==UranianLayer.transit||layer==UranianLayer.progressed;
  final arc=layer==UranianLayer.solarArc;
  final chart=(arc||moving&&selected.any((id)=>id.kind==UranianFactorKind.planet))?engine.at(epoch):null;
  final h=moving&&selected.any((id)=>id.kind==UranianFactorKind.hamburg)?hamburgPoints(epoch,path):null;
  final numbers=selected.where((id)=>id.kind==UranianFactorKind.asteroid).map((id)=>int.parse(id.catalogId)).toSet();
  final a=moving&&numbers.isNotEmpty?calculateCatalog(epoch,path,numbers.map(asteroid).toList()):null;
  for(final id in selected){
   if(out.containsKey(id.key))throw ArgumentError('Tekrarlanan gösterge');
   if(!const [UranianFactorKind.planet,UranianFactorKind.personalPoint,UranianFactorKind.hamburg,UranianFactorKind.asteroid].contains(id.kind))throw ArgumentError('Desteklenmeyen hız göstergesi');
   if(id.kind==UranianFactorKind.personalPoint&&!const ['ASC','MC','Aries'].contains(id.catalogId))throw ArgumentError('Bilinmeyen kişisel nokta');
   if(id.kind==UranianFactorKind.hamburg&&!hamburgNames.contains(id.catalogId))throw ArgumentError('Bilinmeyen Hamburg noktası');
   double v;
   if(id.kind==UranianFactorKind.personalPoint&&id.catalogId=='Aries'){v=0;}
   else if(arc){v=chart!.planets.singleWhere((p)=>p.name=='Sun').speed;}
   else if(!moving){v=0;}
   else if(id.kind==UranianFactorKind.planet){v=chart!.planets.singleWhere((p)=>p.name==id.catalogId).speed;}
   else if(id.kind==UranianFactorKind.hamburg){if(h!.errors.containsKey(id.catalogId))throw StateError('Hamburg hızı hesaplanamadı');v=h.points.singleWhere((p)=>p.name==id.catalogId).speed;}
   else if(id.kind==UranianFactorKind.asteroid){v=a!.positions.singleWhere((p)=>p.entry.number==int.parse(id.catalogId)).speed;}
   else {throw StateError('ASC/MC hareket hızı henüz doğrulanmadı');}
   out[id.key]=uranianCalendarSpeed(layer,v);
  }
 }
 return Map.unmodifiable(out);
}
