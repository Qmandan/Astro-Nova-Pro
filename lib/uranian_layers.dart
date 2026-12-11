import 'ephemeris.dart';
import 'predictive.dart';
import 'uranian_factor.dart';

/// Keeps chart layers distinct. No missing coordinates are synthesized.
List<UranianFactor> uranianChartLayers(Map<UranianLayer,ChartData> charts){
 if(charts.isEmpty)throw ArgumentError('Harita katmanı seçin');
 final first=charts.values.first.settings;
 final factors=<UranianFactor>[];
 for(final entry in charts.entries){
  final layer=entry.key,c=entry.value;
  if(c.settings.ayanamsa!=null||c.settings.nodeMode!=first.nodeMode||c.settings.meanHouses!=first.meanHouses||c.settings.mode!=first.mode)throw ArgumentError('Uyumsuz harita ayarları');
  final prefix=switch(layer){
   UranianLayer.natal=>'Natal',
   UranianLayer.transit=>'Transit',
   UranianLayer.solarArc=>'Solar Arc',
   UranianLayer.progressed=>'Progres',
   UranianLayer.secondaryNatal=>'İkinci natal',
  };
  for(final p in c.planets){
   factors.add(UranianFactor(UranianFactorId(layer,UranianFactorKind.planet,p.name),'$prefix • ${p.name}',p.longitude));
  }
  for(final p in [Planet('ASC',c.asc,0),Planet('MC',c.mc,0),Planet('Aries',0,0)]){
   factors.add(UranianFactor(UranianFactorId(layer,UranianFactorKind.personalPoint,p.name),'$prefix • ${p.name}',p.longitude));
  }
 }
 uranianFactorPositions(factors);
 return List.unmodifiable(factors);
}

List<UranianFactor> calculateUranianLayers(Predictive engine,DateTime birth,DateTime target,Set<UranianLayer> layers){
 if(!birth.isUtc||!target.isUtc||target.isBefore(birth)||layers.isEmpty||layers.contains(UranianLayer.secondaryNatal))throw ArgumentError('Geçersiz tarih veya katman');
 if(engine.settings.ayanamsa!=null)throw ArgumentError('Tropikal harita gerekli');
 return uranianChartLayers({
  for(final layer in layers)layer:switch(layer){
   UranianLayer.natal=>engine.at(birth),
   UranianLayer.transit=>engine.at(target),
   UranianLayer.solarArc=>engine.solarArc(birth,target),
   UranianLayer.progressed=>engine.progressed(birth,target),
   UranianLayer.secondaryNatal=>throw ArgumentError('İkinci natal harita ayrıca sağlanmalı'),
  }
 });
}
