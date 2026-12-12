import 'dart:convert';
import 'dart:io';
class CatalogEntry {
 final String name, query; final int? number;
 const CatalogEntry(this.name,this.query,{this.number});
 String get key=>number==null?'star:$query':'asteroid:$number';
}
const asteroidNames=<int,String>{1:'Ceres',2:'Pallas',3:'Juno',4:'Vesta',5:'Astraea',6:'Hebe',7:'Iris',8:'Flora',9:'Metis',10:'Hygiea',16:'Psyche',19:'Fortuna',42:'Isis',80:'Sappho',118:'Peitho',122:'Gerda',157:'Dejanira',433:'Eros',763:'Cupido',1221:'Amor',1566:'Icarus',1862:'Apollo',2060:'Chiron',2101:'Adonis',2212:'Hephaistos',3552:'Don Quixote',3811:'Karma',5143:'Heracles',7066:'Nessus',8405:'Asbolus',10199:'Chariklo',10370:'Hylonome',28978:'Ixion',50000:'Quaoar',90377:'Sedna',136108:'Haumea',136199:'Eris',136472:'Makemake',5145:'Pholus',1181:'Lilith',11:'Parthenope',12:'Victoria',13:'Egeria',14:'Irene',15:'Eunomia',17:'Thetis',18:'Melpomene',20:'Massalia',21:'Lutetia',22:'Kalliope',23:'Thalia',24:'Themis',25:'Phocaea',26:'Proserpina',27:'Euterpe',28:'Bellona',29:'Amphitrite',30:'Urania',31:'Euphrosyne',32:'Pomona',33:'Polyhymnia',34:'Circe',35:'Leukothea',36:'Atalante',37:'Fides',38:'Leda',39:'Laetitia',40:'Harmonia',41:'Daphne',43:'Ariadne',44:'Nysa',45:'Eugenia',46:'Hestia',47:'Aglaja',48:'Doris',49:'Pales',50:'Virginia',51:'Nemausa',52:'Europa',53:'Kalypso',54:'Alexandra',55:'Pandora',56:'Melete',57:'Mnemosyne',58:'Concordia',59:'Elpis',60:'Echo',61:'Danae'};
CatalogEntry asteroid(int n){if(n<1||n>2000000000-10000)throw ArgumentError('Geçersiz asteroid numarası');return CatalogEntry(asteroidNames[n]??'Asteroid $n','$n',number:n);}
int swissId(int n)=>const {1:17,2:18,3:19,4:20,2060:15,5145:16}[n]??(10000+n);
List<CatalogEntry> parseStars(String text){final out=<String,CatalogEntry>{};for(final line in text.split('\n')){final s=line.trim();if(s.isEmpty||s.startsWith('#'))continue;final f=s.split(',');if(f.length<14)continue;final id=f[1].trim();if(id.isEmpty)continue;final name=f[0].trim();out.putIfAbsent(id.toLowerCase(),()=>CatalogEntry(name.isEmpty?id:name,',$id'));}return out.values.toList()..sort((a,b)=>a.name.toLowerCase().compareTo(b.name.toLowerCase()));}
List<CatalogEntry> loadStars(String path)=>parseStars(File('$path/sefstars.txt').readAsStringSync(encoding: latin1));

// Swiss name file: numbered records; ignore comments and unrecognized lines.
List<CatalogEntry> parseAsteroidNames(String text){
 final out=<int,CatalogEntry>{};
 for(final line in text.split('\n')){
 final m=RegExp(r'^\s*(\d+)\s+([^#]+)').firstMatch(line);
 if(m==null)continue;
 final n=int.tryParse(m.group(1)!);final name=m.group(2)!.trim();
 if(n==null||n<1||n>1999990000||name.isEmpty)continue;
 out[n]=CatalogEntry(name,'$n',number:n);
 }
 return out.values.toList();
}
List<CatalogEntry> loadAsteroidNames(String path)=>parseAsteroidNames(File('$path/seasnam.txt').readAsStringSync(encoding:latin1));
