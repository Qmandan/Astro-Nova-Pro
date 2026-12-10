import 'catalog.dart';
import 'catalog_engine.dart';
const dignityStars=[CatalogEntry('Regulus',',alLeo'),CatalogEntry('Spica',',alVir'),CatalogEntry('Algol',',bePer')];
Map<String,double> calculateDignityStars(DateTime utc,String path){
 final report=calculateCatalog(utc,path,dignityStars);
 if(report.errors.isNotEmpty||report.positions.length!=3)throw StateError('Sabit yıldız hesaplaması eksik: ${report.errors}');
 return {for(final p in report.positions)p.entry.name.toLowerCase():p.longitude};
}
