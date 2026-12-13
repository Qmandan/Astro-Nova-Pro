import 'catalog.dart';
import 'catalog_engine.dart';
import 'hamburg.dart';
import 'predictive.dart';
import 'uranian_factor.dart';

double uranianCatalogLongitude(double x,double? solarArc)=>wrap(x+(solarArc??0));

/// Solar arc uses natal positions plus the same arc as the planetary chart.
List<UranianFactor> uranianCatalogLayer(UranianLayer layer,DateTime epoch,String path,{Set<String> hamburg=const {},Set<int> asteroids=const {},double? solarArc}){
 if(!epoch.isUtc||hamburg.any((n)=>!hamburgNames.contains(n)))throw ArgumentError('Geçersiz tarih veya Hamburg göstergesi');
 if(layer==UranianLayer.solarArc?(solarArc==null||!solarArc.isFinite):solarArc!=null)throw ArgumentError('Geçersiz güneş yayı');
 final factors=<UranianFactor>[];
 double longitude(double x)=>uranianCatalogLongitude(x,solarArc);
 if(hamburg.isNotEmpty){
  final r=hamburgPoints(epoch,path);
  for(final name in hamburg){
   final matches=r.points.where((p)=>p.name==name).toList();
   if(r.errors.containsKey(name)||matches.length!=1||!matches.single.longitude.isFinite)throw StateError('Hamburg hesaplanamadı: $name');
   factors.add(UranianFactor(UranianFactorId(layer,UranianFactorKind.hamburg,name),'${layer.name} • $name',longitude(matches.single.longitude)));
  }
 }
 if(asteroids.isNotEmpty){
  final entries=asteroids.map(asteroid).toList();
  final r=calculateCatalog(epoch,path,entries);
  if(r.errors.isNotEmpty||r.positions.length!=entries.length)throw StateError('Asteroit hesaplanamadı: ${r.errors}');
  for(final n in asteroids){
   final p=r.positions.singleWhere((p)=>p.entry.number==n);
   factors.add(UranianFactor(UranianFactorId(layer,UranianFactorKind.asteroid,'$n'),'${layer.name} • ${p.entry.name} ($n)',longitude(p.longitude)));
  }
 }
 uranianFactorPositions(factors);
 return List.unmodifiable(factors);
}

List<UranianFactor> calculateUranianCatalogLayers(Predictive engine,DateTime birth,DateTime target,Set<UranianLayer> layers,String path,{Set<String> hamburg=const {},Set<int> asteroids=const {}}){
 if(!birth.isUtc||!target.isUtc||target.isBefore(birth)||layers.isEmpty||layers.contains(UranianLayer.secondaryNatal)||engine.settings.ayanamsa!=null)throw ArgumentError('Geçersiz katman veya tarih');
 final arc=layers.contains(UranianLayer.solarArc)?wrap(engine.progressed(birth,target).planets.first.longitude-engine.at(birth).planets.first.longitude):null;
 return List.unmodifiable([
  for(final layer in layers)...uranianCatalogLayer(layer,layer==UranianLayer.transit?target:layer==UranianLayer.progressed?engine.progressedTime(birth,target):birth,path,hamburg:hamburg,asteroids:asteroids,solarArc:layer==UranianLayer.solarArc?arc:null)
 ]);
}
