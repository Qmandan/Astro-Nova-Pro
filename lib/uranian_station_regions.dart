/// Merge overlapping or touching uncertainty intervals without filling gaps.
List<(DateTime,DateTime)> stationRegions(Iterable<(DateTime,DateTime)> intervals){
 final sorted=intervals.toList();
 for(final (a,b) in sorted){
  if(!a.isUtc||!b.isUtc||b.isBefore(a))throw ArgumentError('Invalid station interval');
 }
 sorted.sort((a,b)=>a.$1.compareTo(b.$1));
 final out=<(DateTime,DateTime)>[];
 for(final (a,b) in sorted){
  if(out.isEmpty||a.isAfter(out.last.$2)){out.add((a,b));}
  else if(b.isAfter(out.last.$2)){out[out.length-1]=(out.last.$1,b);}
 }
 return List.unmodifiable(out);
}
