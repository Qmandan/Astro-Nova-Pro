import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 final env=Platform.environment;
 final skip=env['ASTRO_NATIVE_TEST']!='1';
 test('Bundled Swiss files cover conservative interior endpoints',(){
  final engine=Ephemeris();
  final settings=EngineSettings(mode:EphemerisMode.swiss,path:env['ASTRO_EPHE_PATH']!);
  for(final date in [DateTime.utc(1,7,1),DateTime.utc(5399,7,1)]){
   final chart=settings.calculate(engine,date,0,0,'W');
   expect(chart.planets.length,11);
   expect(chart.planets.every((p)=>p.longitude.isFinite&&p.speed.isFinite&&p.latitude!.isFinite),isTrue);
  }
 },skip:skip);
 test('Swiss rejects dates far outside bundled coverage',() async {
  final engine=Ephemeris();
  final source=Directory(env['ASTRO_EPHE_PATH']!);
  final isolated=await Directory.systemTemp.createTemp('swiss-coverage');
  try{
   final rows=jsonDecode(await File('${source.path}/manifest.json').readAsString()) as List;
   for(final row in rows){
    final name=row['path'] as String;
    if(!RegExp(r'^se(pl|mo)_[0-9]+\.se1(name))continue;
    await File('${source.path}/$name').copy('${isolated.path}/$name');
   }
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:isolated.path);
   expect(settings.calculate(engine,DateTime.utc(2000,1,1),0,0,'W').planets.length,11);
   for(final year in [-1000,6000]){
    expect(()=>settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W'),throwsStateError,reason:'Year $year');
   }
  }finally{await isolated.delete(recursive:true);}
 },skip:skip);
 test('Moshier accepts interior dates and rejects far outside its range',(){
  final engine=Ephemeris();
  const settings=EngineSettings(mode:EphemerisMode.moshier);
  for(final year in [-2990,2990]){
   expect(settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W').planets.length,11);
  }
  for(final year in [-4000,4000]){
   expect(()=>settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W'),throwsStateError);
  }
 },skip:skip);
}
).hasMatch(name))continue;
    await File('${source.path}/$name').copy('${isolated.path}/$name');
   }
   final settings=EngineSettings(mode:EphemerisMode.swiss,path:isolated.path);
   expect(settings.calculate(engine,DateTime.utc(2000,1,1),0,0,'W').planets.length,11);
   for(final year in [-1000,6000]){
    expect(()=>settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W'),throwsStateError,reason:'Year $year');
   }
  }finally{await isolated.delete(recursive:true);}
 },skip:skip);
 test('Moshier accepts interior dates and rejects far outside its range',(){
  final engine=Ephemeris();
  const settings=EngineSettings(mode:EphemerisMode.moshier);
  for(final year in [-2990,2990]){
   expect(settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W').planets.length,11);
  }
  for(final year in [-4000,4000]){
   expect(()=>settings.calculate(engine,DateTime.utc(year,7,1),0,0,'W'),throwsStateError);
  }
 },skip:skip);
}
