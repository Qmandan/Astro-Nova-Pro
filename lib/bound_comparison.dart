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
