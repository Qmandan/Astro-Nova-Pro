import 'classical.dart';

/// Classifies dignity evidence, independently of aspect perfection.
class MutualReceptionPair {
 final Reception forward, reverse;
 MutualReceptionPair(Reception forward, Reception reverse)
 : forward=Reception(forward.guest,forward.host,List.unmodifiable(forward.dignities)),
 reverse=Reception(reverse.guest,reverse.host,List.unmodifiable(reverse.dignities)) {
 if(forward.guest==forward.host || forward.guest!=reverse.host ||
 forward.host!=reverse.guest || forward.dignities.isEmpty || reverse.dignities.isEmpty) {
 throw ArgumentError('Invalid reciprocal reception');
 }
 }
 Set<ReceptionDignity> get shared => Set.unmodifiable(forward.dignities.toSet().intersection(reverse.dignities.toSet()));
 bool get hasMixed => forward.dignities.any((a)=>reverse.dignities.any((b)=>a!=b));
 bool get hasSame => shared.isNotEmpty;
 bool get hasMajorBoth => [forward,reverse].every((r)=>r.dignities.any((d)=>d==ReceptionDignity.domicile||d==ReceptionDignity.exaltation));
}

/// Input can be unrestricted candidates or aspect-qualified receptions.
/// Does not infer perfection or impose a historical minimum dignity threshold.
List<MutualReceptionPair> mutualReceptionPairs(Iterable<Reception> receptions){
 final rows=<String,Map<String,Set<ReceptionDignity>>>{};
 for(final r in receptions){
 if(r.guest==r.host||r.dignities.isEmpty)continue;
 (rows.putIfAbsent(r.guest,()=>{}).putIfAbsent(r.host,()=>{})).addAll(r.dignities);
 }
 final result=<MutualReceptionPair>[];
 for(final a in rows.keys){
 for(final b in rows[a]!.keys){
 if(a.compareTo(b)>=0)continue;
 final reverse=rows[b]?[a];
 if(reverse==null)continue;
 result.add(MutualReceptionPair(Reception(a,b,ReceptionDignity.values.where(rows[a]![b]!.contains).toList()),Reception(b,a,ReceptionDignity.values.where(reverse.contains).toList())));
 }
 }
 return List.unmodifiable(result);
}
