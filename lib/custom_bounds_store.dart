import 'dart:convert';
import 'dart:io';
import 'custom_bounds.dart';

/// Caller supplies a file in the application's private data directory.
class CustomBoundsStore {
 final File file;
 CustomBoundsStore(this.file);

 Future<List<CustomBounds>> load() async {
  if(!await file.exists())return const [];
  final data=jsonDecode(await file.readAsString());
  if(data is! Map<String,dynamic>||data['version']!=1||data['tables'] is! List){
   throw const FormatException('Geçersiz term arşivi');
  }
  final tables=<CustomBounds>[];
  for(final item in data['tables'] as List){
   if(item is! Map<String,dynamic>)throw const FormatException('Geçersiz term tablosu');
   tables.add(CustomBounds.fromJson(item));
  }
  _validate(tables);
  return List.unmodifiable(tables);
 }

 static void _validate(List<CustomBounds> tables){
  if(tables.map((t)=>t.name).toSet().length!=tables.length){
   throw ArgumentError('Tekrarlanan tablo adı');
  }
 }

 /// Writes a complete snapshot. Callers must serialize concurrent saves.
 Future<void> save(Iterable<CustomBounds> tables) async {
  final snapshot=tables.toList();
  _validate(snapshot);
  final data=jsonEncode({'version':1,'tables':snapshot.map((t)=>t.toJson()).toList()});
  await file.parent.create(recursive:true);
  final staging=await file.parent.createTemp('.bounds-');
  try{
   final temporary=File('${staging.path}/snapshot.json');
   await temporary.writeAsString(data,flush:true);
   await temporary.rename(file.path);
  }finally{
   await staging.delete(recursive:true);
  }
 }
}
