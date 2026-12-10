import 'custom_bounds.dart';

/// Tetrabiblos I.21, Robbins 1940, pp. 99–101.
/// Rotate triplicity groups, keeping the Saturn/Mercury pair together.
CustomBounds chaldeanBounds({required bool day}){
 final groups=<List<String>>[
  ['Jüpiter'],['Venüs'],
  day?['Satürn','Merkür']:['Merkür','Satürn'],
  ['Mars'],
 ];
 const ends=[8.0,15.0,21.0,26.0,30.0];
 return CustomBounds(day?'Chaldean (Gündüz)':'Chaldean (Gece)',
  List.generate(12,(sign){
   final rulers=<String>[
    for(var i=0;i<4;i++)...groups[(sign+i)%4],
   ];
   return List.generate(5,(i)=>CustomBound(rulers[i],ends[i]));
  }));
}
