import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'uranian_formula.dart';
import 'uranian_presets.dart';

class SavedUranianFormula {
 final String id,name,group;
 final double dial,orb;
 final UranianPreset? preset;
 final List<String> factors;
 final List<FormulaTerm> terms;
 SavedUranianFormula({required this.id,required this.name,required this.dial,required this.orb,this.group='Genel',this.preset,List<String> factors=const [],List<FormulaTerm> terms=const []}):factors=List.unmodifiable(factors),terms=List.unmodifiable(terms){
  if(id.trim().isEmpty||name.trim().isEmpty||group.trim().isEmpty)throw ArgumentError('Geçersiz kayıt');
  if(preset==null&&this.factors.isNotEmpty||preset!=null&&this.terms.isNotEmpty)throw ArgumentError('Karışık formül türü');
  build();
 }
 UranianFormula build()=>preset==null?UranianFormula(name,terms,dial:dial,orb:orb):buildUranianPreset(preset!,factors,dial:dial,orb:orb);
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'group':group,'dial':dial,'orb':orb,'preset':preset?.name,'factors':factors,'terms':[for(final t in terms){'id':t.factorId,'coefficient':t.coefficient}]};
 factory SavedUranianFormula.fromJson(Map<String,dynamic> j)=>SavedUranianFormula(id:j['id'] as String,name:j['name'] as String,group:(j['group'] as String?)??'Genel',dial:(j['dial'] as num).toDouble(),orb:(j['orb'] as num).toDouble(),preset:j['preset']==null?null:UranianPreset.values.byName(j['preset'] as String),factors:List<String>.from(j['factors'] as List),terms:[for(final t in j['terms'] as List)FormulaTerm(t['id'] as String,t['coefficient'] as int)]);
}

class UranianFormulaStore {
 static const key='uranian.formulas.v1';
 static String encode(List<SavedUranianFormula> records){
  if(records.map((r)=>r.id).toSet().length!=records.length)throw ArgumentError('Tekrarlanan kayıt kimliği');
  return jsonEncode({'version':1,'records':records.map((r)=>r.toJson()).toList()});
 }
 static List<SavedUranianFormula> decode(String raw){
  final j=jsonDecode(raw) as Map<String,dynamic>;
  if(j['version']!=1)throw FormatException('Desteklenmeyen formül sürümü');
  final records=[for(final r in j['records'] as List)SavedUranianFormula.fromJson(Map<String,dynamic>.from(r as Map))];
  if(records.map((r)=>r.id).toSet().length!=records.length)throw FormatException('Tekrarlanan kayıt kimliği');
  return records;
 }
 /// Merge is non-destructive. Identical records are skipped; conflicting
 /// identities receive new IDs without changing their mathematical settings.
 static List<SavedUranianFormula> merge(List<SavedUranianFormula> existing,String backup){
  encode(existing);
  final incoming=decode(backup);
  final out=[...existing];
  final used={for(final r in existing)r.id:r};
  final reserved={...used.keys,...incoming.map((r)=>r.id)};
  for(final r in incoming){
   final old=used[r.id];
   if(old==null){out.add(r);used[r.id]=r;continue;}
   if(jsonEncode(old.toJson())==jsonEncode(r.toJson()))continue;
   var suffix=1;
   var id='${r.id}-import-$suffix';
   while(reserved.contains(id)){suffix++;id='${r.id}-import-$suffix';}
   final copy=SavedUranianFormula.fromJson({...r.toJson(),'id':id});
   reserved.add(id);used[id]=copy;out.add(copy);
  }
  return out;
 }
 static Future<List<SavedUranianFormula>> load() async {
  final prefs=await SharedPreferences.getInstance();
  final raw=prefs.getString(key);
  return raw==null?[]:decode(raw);
 }
 static Future<void> save(List<SavedUranianFormula> records) async {
  final raw=encode(records);
  final prefs=await SharedPreferences.getInstance();
  if(!await prefs.setString(key,raw))throw StateError('Formüller kaydedilemedi');
 }
}
