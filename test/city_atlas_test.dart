import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/city_atlas.dart';
void main(){test('Turkish search and country filter',(){final c=AtlasCity([1,'İzmir','Izmir','Smyrna',38.4,27.1,'TR','35',100,'Europe/Istanbul']);expect(searchAtlas([c],'izmir','TR').single.id,1);expect(searchAtlas([c],'smyrna','TR').length,1);expect(searchAtlas([c],'izmir','US'),isEmpty);});}
