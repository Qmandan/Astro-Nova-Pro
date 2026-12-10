import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog.dart';
import 'package:astro_nova_pro/catalog_engine.dart';
import 'package:astro_nova_pro/catalog_graph.dart';
void main(){test('endpoint, stable keys, missing samples and retro count',(){final a=DateTime.utc(2026),b=a.add(const Duration(hours:7)),e=asteroid(433);final r=scanCatalogGraph(a,b,[e],(t){final x=CatalogReport();if(t==a)x.positions.add(CatalogPosition(e,359,0,-1,0,0,'test'));else{x.errors[e.key]='missing';}return x;});expect(r.samples.length,3);expect(r.samples.last.utc,b);expect(r.samples.first.positions[e.key],359);expect(r.samples.last.positions,isEmpty);expect(r.retroSamples[e.key],1);expect(r.errors.length,1);});}
