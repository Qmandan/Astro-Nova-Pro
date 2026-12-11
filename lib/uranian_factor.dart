import 'dart:convert';

enum UranianLayer { natal, transit, solarArc, progressed, secondaryNatal }
enum UranianFactorKind { planet, personalPoint, hamburg, asteroid, fixedStar, midpoint, formula }

class UranianFactorId {
 final UranianLayer layer;
 final UranianFactorKind kind;
 final String catalogId;
 UranianFactorId(this.layer,this.kind,this.catalogId){
  if(catalogId.trim().isEmpty)throw ArgumentError('Boş gösterge kimliği');
  if(kind==UranianFactorKind.asteroid){
   final n=int.tryParse(catalogId);
   if(n==null||n<1||n>1999990000||n.toString()!=catalogId)throw ArgumentError('Geçersiz asteroit numarası');
  }
 }
 String get key=>jsonEncode([1,layer.name,kind.name,catalogId]);
 factory UranianFactorId.parse(String key){
  final a=jsonDecode(key);
  if(a is! List||a.length!=4||a[0]!=1)throw FormatException('Geçersiz gösterge kimliği');
  return UranianFactorId(UranianLayer.values.byName(a[1] as String),UranianFactorKind.values.byName(a[2] as String),a[3] as String);
 }
 @override bool operator ==(Object other)=>other is UranianFactorId&&layer==other.layer&&kind==other.kind&&catalogId==other.catalogId;
 @override int get hashCode=>Object.hash(layer,kind,catalogId);
}

class UranianFactor {
 final UranianFactorId id;
 final String label;
 final double longitude;
 UranianFactor(this.id,this.label,this.longitude){
  if(label.trim().isEmpty||!longitude.isFinite)throw ArgumentError('Geçersiz gösterge');
 }
}

Map<String,double> uranianFactorPositions(Iterable<UranianFactor> factors){
 final out=<String,double>{};
 for(final f in factors){
  if(out.containsKey(f.id.key))throw ArgumentError('Tekrarlanan gösterge: ${f.id.key}');
  out[f.id.key]=f.longitude;
 }
 return Map.unmodifiable(out);
}
