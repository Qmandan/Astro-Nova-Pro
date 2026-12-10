import 'custom_bounds.dart';
import 'classical.dart';

/// Compare existing term profiles without changing the selected chart profile.
Map<BoundProfile,String> compareBoundRulers(double longitude,{
 Iterable<BoundProfile> profiles=BoundProfile.values,
 BoundSignBoundary boundary=BoundSignBoundary.zeroBased,
}){
 if(!longitude.isFinite)throw ArgumentError.value(longitude,'longitude');
 return Map.unmodifiable({
  for(final profile in profiles)
   profile:boundRuler(longitude,boundProfile:profile,boundary:boundary),
 });
}

bool boundProfilesDisagree(double longitude,{
 Iterable<BoundProfile> profiles=BoundProfile.values,
 BoundSignBoundary boundary=BoundSignBoundary.zeroBased,
})=>compareBoundRulers(longitude,profiles:profiles,boundary:boundary).values.toSet().length>1;

Map<BoundProfile,Map<String,int>> compareEssentialScores(double longitude,{
 required bool day,
 Iterable<BoundProfile> profiles=BoundProfile.values,
 BoundSignBoundary boundary=BoundSignBoundary.zeroBased,
 TriplicityProfile triplicity=TriplicityProfile.dorotheus,
}){
 if(!longitude.isFinite)throw ArgumentError.value(longitude,'longitude');
 return Map.unmodifiable({
  for(final profile in profiles)
   profile:Map<String,int>.unmodifiable(essentialScores(longitude,day:day,boundProfile:profile,boundary:boundary,profile:triplicity)),
 });
}

Map<String,Map<String,int>> compareCustomEssentialScores(double longitude,{
 required bool day,
 required Iterable<CustomBounds> tables,
 BoundSignBoundary boundary=BoundSignBoundary.zeroBased,
 TriplicityProfile triplicity=TriplicityProfile.dorotheus,
}){
 if(!longitude.isFinite)throw ArgumentError.value(longitude,'longitude');
 final result=<String,Map<String,int>>{};
 for(final table in tables){
  if(result.containsKey(table.name))throw ArgumentError('Tekrarlanan tablo adı');
  result[table.name]=Map.unmodifiable(essentialScores(longitude,day:day,customBounds:table,boundary:boundary,profile:triplicity));
 }
 return Map.unmodifiable(result);
}
