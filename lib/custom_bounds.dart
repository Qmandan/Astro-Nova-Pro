import 'analysis.dart';
import 'classical.dart';

const boundPlanets={'Merkür','Venüs','Mars','Jüpiter','Satürn'};

class CustomBound {
 final String ruler;
 final double end;
 const CustomBound(this.ruler,this.end);
}

class CustomBounds {
 final String name;
 final List<List<CustomBound>> signs;
 CustomBounds(String name,Iterable<Iterable<CustomBound>> rows)
  :name=name.trim(),signs=List.unmodifiable(rows.map((r)=>List<CustomBound>.unmodifiable(r))){
  if(this.name.isEmpty||signs.length!=12)throw ArgumentError('Tablo adı ve 12 burç gerekli');
  for(final row in signs){
   if(row.length!=5||row.map((r)=>r.ruler).toSet().length!=5)throw ArgumentError('Her burçta beş farklı term yöneticisi gerekli');
   var previous=0.0;
   for(final term in row){
    if(!boundPlanets.contains(term.ruler)||!term.end.isFinite||term.end<=previous||term.end>30)throw ArgumentError('Geçersiz term aralığı');
    previous=term.end;
   }
   if(previous!=30)throw ArgumentError('Son sınır 30 derece olmalı');
  }
 }
 String ruler(double longitude,{BoundSignBoundary boundary=BoundSignBoundary.zeroBased}){
  if(!longitude.isFinite)throw ArgumentError.value(longitude,'longitude');
  final l=norm(longitude);
  var sign=l~/30;
  var degree=l%30;
  if(boundary==BoundSignBoundary.firstDegreePreviousSign&&degree<1){
   sign=(sign+11)%12;
   degree+=29;
  }
  return signs[sign].firstWhere((t)=>degree<t.end).ruler;
 }
}
