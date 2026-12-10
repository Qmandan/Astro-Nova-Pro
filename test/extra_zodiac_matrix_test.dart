import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';
import '../lib/extra_points.dart';
import '../lib/catalog.dart';
import '../lib/catalog_engine.dart';

double distance(double a,double b)=>((a-b+180)%360-180).abs();

void main(){
 test('AUDIT-02H engine zodiac matrix and catalog agreement',(){
  final env=Platform.environment;
  final swiss=env['ASTRO_EPHE_PATH']!,jpl=env['ASTRO_JPL_PATH']!;
  // JPL supplies planetary ephemerides; minor bodies still require Swiss files.
  final asteroidFile=File('$swiss/seas_18.se1');
  expect(asteroidFile.existsSync(),isTrue);
  final jplAsteroidFile=File('$jpl/seas_18.se1');
  if(!jplAsteroidFile.existsSync())asteroidFile.copySync(jplAsteroidFile.path);
  final engine=Ephemeris();
  var charts=0,positions=0,errors=0,comparisons=0;
  final failures=<String,int>{};
  final reasons=<String,String>{};
  for(final date in [DateTime.utc(2000,1,1,12),DateTime.utc(2025,7,1,12)]){
   for(final mode in EphemerisMode.values){
    final path=mode==EphemerisMode.jpl?jpl:swiss;
    EngineSettings settings(Ayanamsa? a)=>EngineSettings(mode:mode,path:path,jplFile:env['ASTRO_JPL_FILE']??'de440.eph',ayanamsa:a,nodeMode:LunarNodeMode.meanNode);
    final tropical=calculateExtra(date,path,settings:settings(null));
    for(final a in <Ayanamsa?>[null,...Ayanamsa.values]){
     final s=settings(a);
     final c=s.calculate(engine,date,0,0,'W');
     final extra=calculateExtra(date,path,settings:s);
     expect(extra.positions['Ortalama Kuzey Ay Düğümü'],isNotNull);
     expect(distance(extra.positions['Ortalama Kuzey Ay Düğümü']!,c.planets.last.longitude),lessThan(1e-7));
     for(final name in [...extraBodies.keys,...fixedStars]){
      expect(extra.positions.containsKey(name)!=extra.errors.containsKey(name),isTrue,reason:'$mode $a $name');
      if(extra.positions.containsKey(name)){positions++;}else{errors++;expect(extra.errors[name],isNotEmpty);final key='${mode.name}: $name';failures.update(key,(v)=>v+1,ifAbsent:()=>1);reasons[key]=extra.errors[name]!;}
     }
     final reset=calculateExtra(date,path,settings:settings(null));
     expect(reset.positions.keys.toSet(),tropical.positions.keys.toSet());
     for(final name in tropical.positions.keys){expect(distance(reset.positions[name]!,tropical.positions[name]!),lessThan(1e-7));}
     if(mode==EphemerisMode.swiss){
      final entries=[for(final n in [1,2,3,4,2060,5145])asteroid(n),const CatalogEntry('Regulus','Regulus')];
      final catalog=calculateCatalog(date,path,entries,ayanamsa:a);
      expect(catalog.errors,isEmpty);
      expect(catalog.positions.length,entries.length);
      final base=calculateCatalog(date,path,entries);
      for(var i=0;i<entries.length;i++){
       final p=catalog.positions[i],q=base.positions[i];
       expect(extra.positions[p.entry.name],isNotNull);
       expect(distance(p.longitude,extra.positions[p.entry.name]!),lessThan(1e-6));
       expect(distance(p.ra,q.ra),lessThan(1e-7));
       expect(p.declination,closeTo(q.declination,1e-7));
       comparisons+=3;
      }
     }
     charts++;
    }
   }
  }
  expect(charts,36);expect(positions+errors,684);expect(errors,0,reason:failures.toString());expect(comparisons,252);
  for(final e in failures.entries){print('AUDIT-02H unavailable ${e.key} count=${e.value} reason=${reasons[e.key]}');}
  print('AUDIT-02H matrix charts=$charts positions=$positions errors=$errors catalog_checks=$comparisons');
 },skip:Platform.environment['ASTRO_NATIVE_TEST']!='1');
}
