import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/catalog_groups.dart';
import 'package:astro_nova_pro/catalog_engine.dart';
void main(){test('group round trip',(){final g={'Favoriler':['asteroid:433','star:,alTau']};expect(decodeGroups(encodeGroups(g)),g);});test('CSV escapes quotes',(){final r=CatalogReport();r.errors['x']='a"b';expect(catalogCsv(r),contains('"a""b"'));});}
