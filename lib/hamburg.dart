import 'dart:ffi' as f;
import 'dart:io';
import 'package:ffi/ffi.dart';
import 'ephemeris.dart';
import 'midpoints.dart';
const hamburgNames=['Cupido','Hades','Zeus','Kronos','Apollon','Admetos','Vulkanus','Poseidon'];
class HamburgResult {
 final List<Planet> points; final Map<String,String> errors;
 HamburgResult(this.points,this.errors);
}
// Pinned Witte/Sieggruen–Neely elements from the bundled seorbel.txt.
// Validate each record independently, including records outside the first eight.
const _trustedHamburgElements = <String, String>{
  'Cupido': 'J1900,J1900,163.7409,40.99837,0.00460,171.4333,129.8325,1.0833',
  'Hades': 'J1900,J1900,27.6496,50.66744,0.00245,148.1796,161.3339,1.0500',
  'Zeus': 'J1900,J1900,165.1232,59.21436,0.00120,299.0440,0.0000,0.0000',
  'Kronos': 'J1900,J1900,169.0193,64.81690,0.00305,208.8801,0.0000,0.0000',
  'Apollon': 'J1900,J1900,138.0533,70.29949,0.00000,0.0000,0.0000,0.0000',
  'Admetos': 'J1900,J1900,351.3350,73.62765,0.00000,0.0000,0.0000,0.0000',
  'Vulkanus': 'J1900,J1900,55.8983,77.25568,0.00000,0.0000,0.0000,0.0000',
  'Poseidon': 'J1900,J1900,165.5163,83.66907,0.00000,0.0000,0.0000,0.0000',
};

Map<String, String> hamburgElementErrors(String source) {
  final records = <String, List<String>>{};
  for (final line in source.split('\n')) {
    final fields = line.split('#').first.split(',').map((s) => s.trim()).toList();
    if (fields.length < 9) continue;
    final name = fields[8] == 'Vulcanus' ? 'Vulkanus' : fields[8];
    if (!_trustedHamburgElements.containsKey(name)) continue;
    (records[name] ??= []).add(fields.length == 9 ? fields.take(8).join(',') : '');
  }
  return {
    for (final entry in _trustedHamburgElements.entries)
      if (records[entry.key]?.length != 1 ||
          records[entry.key]!.single != entry.value)
        entry.key: 'seorbel.txt • kaynak kaydı eksik, yinelenmiş veya değiştirilmiş',
  };
}

// Swiss numbers fictional elements by file order. When a row is missing,
// looking up 40+i without verifying its name silently shifts all later IDs.
Map<String, List<int>> _hamburgSlots(f.DynamicLibrary lib, int recordCount) {
  final nameOf = lib.lookupFunction<
    f.Pointer<f.Char> Function(f.Int32, f.Pointer<f.Char>),
    f.Pointer<f.Char> Function(int, f.Pointer<f.Char>)
  >('swe_get_planet_name');
  final buffer = calloc<f.Char>(256);
  final slots = <String, List<int>>{};
  try {
    for (var slot = 40; slot < 40 + recordCount; slot++) {
      buffer[0] = 0;
      nameOf(slot, buffer);
      final raw = buffer.cast<Utf8>().toDartString().trim();
      final name = raw == 'Vulcanus' ? 'Vulkanus' : raw;
      if (hamburgNames.contains(name)) (slots[name] ??= []).add(slot);
    }
    return slots;
  } finally {
    calloc.free(buffer);
  }
}

HamburgResult hamburgPoints(
  DateTime utc,
  String path,
) => withSwiss(EngineSettings(path: path), () {
  final file = File('$path/seorbel.txt');
  if (!file.existsSync())
    throw StateError(
      'seorbel.txt gerekli; varsayılan yörüngeye sessiz geçiş engellendi.',
    );
  // Swiss can use built-in elements for an unreadable file.
  final source = file.readAsStringSync();
  final sourceErrors = hamburgElementErrors(source);
  final recordCount = source.split('\n').where((line) =>
      line.split('#').first.trim().isNotEmpty).length;
  if (recordCount > 960) throw StateError('seorbel.txt kayıt sınırı aşıldı');
  final lib = Ephemeris().lib;
  final p = path.toNativeUtf8();
  final xx = calloc<f.Double>(6), err = calloc<f.Char>(256);
  try {
    lib.lookupFunction<
      f.Void Function(f.Pointer<f.Char>),
      void Function(f.Pointer<f.Char>)
    >('swe_set_ephe_path')(p.cast<f.Char>());
    final calc = lib.lookupFunction<CalcN, CalcD>('swe_calc_ut');
    final slots = _hamburgSlots(lib, recordCount);
    final points = <Planet>[], errors = <String, String>{};
    final jd = 2440587.5 + utc.millisecondsSinceEpoch / 86400000.0;
    for (final name in hamburgNames) {
      if (sourceErrors.containsKey(name)) {
        errors[name] = sourceErrors[name]!;
        continue;
      }
      final ids = slots[name];
      if (ids == null || ids.length != 1) {
        errors[name] =
            'seorbel.txt • ${ids == null ? "kayıt yok" : "yinelenen gösterge"}';
        continue;
      }
      err[0] = 0;
      final r = calc(jd, ids.single, 4 | 256, xx, err);
      if (!engineMatches(r, EphemerisMode.moshier) ||
          !xx[0].isFinite ||
          !xx[3].isFinite) {
        final message = err.cast<Utf8>().toDartString();
        errors[name] = message.isEmpty ? 'Konum hesaplanamadı' : message;
        continue;
      }
      points.add(Planet(name, xx[0], xx[3]));
    }
    return HamburgResult(points, errors);
  } finally {
    calloc.free(p);
    calloc.free(xx);
    calloc.free(err);
  }
});

class PlanetPicture {final Planet a,b,c;final double longitude;PlanetPicture(this.a,this.b,this.c):longitude=normalize(a.longitude+b.longitude-c.longitude,360);}
List<PlanetPicture> planetPictures(List<Planet> points){
 final result=<PlanetPicture>[];
 for(var i=0;i<points.length;i++){for(var j=i+1;j<points.length;j++){for(var k=0;k<points.length;k++){if(k!=i&&k!=j)result.add(PlanetPicture(points[i],points[j],points[k]));}}}return result;
}

// Target-specific search: do not allocate the complete cubic picture list.
List<PlanetPicture> matchingPlanetPictures(List<Planet> points,Planet target,double dial,double orb){
 if(!const [11.25,22.5,45.0,90.0,180.0,360.0].contains(dial)||!orb.isFinite||orb<0||orb>dial/2)throw ArgumentError('Geçersiz kadran veya orb');
 if(!target.longitude.isFinite||points.any((p)=>!p.longitude.isFinite))throw ArgumentError('Geçersiz boylam');
 final candidates=points.where((p)=>!identical(p,target)).toList();
 final hits=<PlanetPicture>[];
 for(var i=0;i<candidates.length;i++){for(var j=i+1;j<candidates.length;j++){for(var k=0;k<candidates.length;k++){
 if(k==i||k==j)continue;
 final a=candidates[i],b=candidates[j],c=candidates[k];
 if(dialDistance(target.longitude,normalize(a.longitude+b.longitude-c.longitude,360),dial)<=orb)hits.add(PlanetPicture(a,b,c));
 }}}
 hits.sort((a,b)=>dialDistance(target.longitude,a.longitude,dial).compareTo(dialDistance(target.longitude,b.longitude,dial)));
 return hits;
}
