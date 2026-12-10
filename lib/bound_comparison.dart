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

class BoundComparisonRow {
 final String name;
 final BoundProfile? profile;
 final String ruler;
 final Map<String,int> scores;
 BoundComparisonRow(this.name,this.profile,this.ruler,Map<String,int> scores):scores=Map.unmodifiable(scores);
}

List<BoundComparisonRow> compareAllBounds(double longitude,{
 required bool day,
 Iterable<BoundProfile> profiles=BoundProfile.values,
 Iterable<CustomBounds> tables=const [],
 BoundSignBoundary boundary=BoundSignBoundary.zeroBased,
 TriplicityProfile triplicity=TriplicityProfile.dorotheus,
}){
 if(!longitude.isFinite)throw ArgumentError.value(longitude,'longitude');
 final custom=tables.toList();
 final scores=compareCustomEssentialScores(longitude,day:day,tables:custom,boundary:boundary,triplicity:triplicity);
 return List.unmodifiable([
  for(final p in profiles.toSet())
   BoundComparisonRow(p.name,p,boundRuler(longitude,boundProfile:p,boundary:boundary),essentialScores(longitude,day:day,boundProfile:p,boundary:boundary,profile:triplicity)),
  for(final t in custom)
   BoundComparisonRow(t.name,null,t.ruler(longitude,boundary:boundary),scores[t.name]!),
 ]);
}
