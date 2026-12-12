import 'chart_studio.dart';
import 'chart_session.dart';
import 'uranian_layers_panel.dart';
import 'historical_calendar.dart';
import 'accidental_panel.dart';
import 'figuris_panel.dart';
import 'almuten_panel.dart';
import 'city_atlas.dart';
import 'offline_install.dart';
import 'ephemeris_download_panel.dart';
import 'sweph_bridge.dart';
import 'ephemeris_store.dart';
import 'catalog_panel.dart';
import 'graph_panel.dart';
import 'dynamic_panel.dart';
import 'extra_panel.dart';
import 'dart:convert';
import 'chart_wheel.dart';
export 'chart_wheel.dart' show Wheel;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'historical_time.dart';
import 'ephemeris.dart';
import 'analysis.dart';
import 'reports.dart';
import 'pro_panel.dart';
import 'midpoint_panel.dart';
import 'hamburg_panel.dart';
import 'primary_panel.dart';
import 'predictive_panel.dart';
import 'relationship_panel.dart';

String normalizeBirthInput(String raw) {
  final m = RegExp(
    r'^(\d{2})\.(\d{2})\.(\d{4})\s*-\s*(\d{2}):(\d{2})$',
  ).firstMatch(raw.trim());
  return m == null ? raw.trim() : '${m[3]}-${m[2]}-${m[1]} ${m[4]}:${m[5]}';
}

String displayBirthInput(String raw) {
  final m = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$',
  ).firstMatch(raw.trim());
  return m == null ? raw : '${m[3]}.${m[2]}.${m[1]} - ${m[4]}:${m[5]}';
}

late final HistoricalTime historicalTime;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    historicalTime = HistoricalTime(
      await rootBundle.loadString('assets/tzdb/transitions.json'),
    );
    runApp(const AstroApp());
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(child: Text('Saat dilimi verisi yüklenemedi: $e')),
        ),
      ),
    );
  }
}

class AstroApp extends StatelessWidget {
  const AstroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Astro Nova Pro',
    theme: ThemeData.dark(useMaterial3: true),
    home: const Home(),
  );
}

const cities = {
  'İzmir': [38.4237, 27.1428, 'Europe/Istanbul'],
  'İstanbul': [41.0082, 28.9784, 'Europe/Istanbul'],
  'Ankara': [39.9334, 32.8597, 'Europe/Istanbul'],
  'Londra': [51.5074, -0.1278, 'Europe/London'],
  'Berlin': [52.52, 13.405, 'Europe/Berlin'],
  'New York': [40.7128, -74.006, 'America/New_York'],
};

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final fields = List.generate(7, (_) => TextEditingController());
  final labels = [
    'Profil adı',
    'Doğum tarihi ve saati',
    'Saat dilimi (IANA)',
    'Enlem',
    'Boylam',
    'Kişisel not',
    'Manuel UTC farkı (dakika; boş bırakılabilir)',
  ];
  final orbs = <int, double>{
    0: 8,
    60: 5,
    90: 7,
    120: 7,
    180: 8,
    30: 2,
    45: 2,
    135: 2,
    150: 3,
  };
  List<Map<String, dynamic>> profiles = [];
  CivilCalendar calendar = CivilCalendar.gregorian;
  String system = 'P', message = '';
  ChartData? data;
  bool ai = false;
  bool installing = false;
  bool preparing = true;
  EphemerisMode mode = EphemerisMode.swiss;
  Ayanamsa? ayanamsa;
  bool meanHouses = true;
  LunarNodeMode nodeMode = LunarNodeMode.trueNode;
  final jpl = TextEditingController(text: "de431.eph");
  @override
  void initState() {
    super.initState();
    fields[2].text = 'Europe/Istanbul';
    load();
  }

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        ai = p.getBool('ai') ?? false;
        meanHouses = p.getBool('meanHouses') ?? true;
        mode = EphemerisMode.values.firstWhere(
          (m) => m.name == p.getString('engine'),
          orElse: () => EphemerisMode.swiss,
        );
        ayanamsa =
            Ayanamsa.values
                .where((a) => a.name == p.getString('ayanamsa'))
                .firstOrNull;
        nodeMode = LunarNodeMode.values.firstWhere(
          (n) => n.name == p.getString('nodeMode'),
          orElse: () => LunarNodeMode.trueNode,
        );
        jpl.text = p.getString('jplFile') ?? 'de431.eph';
        try {
          profiles =
              (jsonDecode(p.getString('profiles') ?? '[]') as List)
                  .map((x) => Map<String, dynamic>.from(x as Map))
                  .toList();
        } catch (_) {
          message = 'Profil verisi okunamadı.';
        }
      });
      if (mode == EphemerisMode.swiss) {
        await prepareOffline();
      }
    } catch (e) {
      if (mounted) setState(() => message = 'Başlangıç kontrolü başarısız: $e');
    } finally {
      if (mounted) setState(() => preparing = false);
    }
  }

  Future<void> persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('profiles', jsonEncode(profiles));
    await p.setBool('ai', ai);
    await p.setBool('meanHouses', meanHouses);
    await p.setString('engine', mode.name);
    await p.setString('jplFile', jpl.text);
    await p.setString('ayanamsa', ayanamsa?.name ?? 'tropical');
    await p.setString('nodeMode', nodeMode.name);
  }

  void save() {
    if (fields[0].text.trim().isEmpty) {
      setState(() => message = 'Profil adı gerekli.');
      return;
    }
    setState(() {
      profiles.add({
        'fields': fields.map((f) => f.text).toList(),
        'system': system,
        'calendar': calendar.name,
      });
    });
    persist();
  }

  DateTime wallTime() {
    final raw = fields[1].text.trim();
    final m = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$',
    ).firstMatch(normalizeBirthInput(raw));
    if (m == null) throw FormatException('Tarih biçimi: GG.AA.YYYY - SS:DD');
    final v = List.generate(5, (i) => int.parse(m.group(i + 1)!));
    return calendarWallTime(
      v[0],
      v[1],
      v[2],
      hour: v[3],
      minute: v[4],
      calendar: calendar,
    );
  }

  DateTime utc() {
    final wall = wallTime();
    if (fields[6].text.trim().isNotEmpty) {
      final offset = int.parse(fields[6].text);
      if (offset.abs() > 840) throw FormatException('UTC farkı geçersiz.');
      return wall.subtract(Duration(minutes: offset));
    }
    final matches = historicalTime.candidates(wall, fields[2].text.trim());
    if (matches.isEmpty)
      throw FormatException(
        'Bu yerel saat mevcut değil (saat ileri alınmış olabilir). Tarihi kontrol edin.',
      );
    if (matches.length > 1)
      throw FormatException(
        'Yerel saat iki kez yaşandı. UTC seçenekleri: ${matches.map((t) => t.toIso8601String()).join(" / ")}. Manuel UTC farkını dakika olarak girin.',
      );
    return matches.single;
  }

  Future<void> prepareOffline() async {
    if (!mounted || installing) return;
    setState(() => installing = true);
    try {
      final result = await installOfflineEphemerisResult(repair: true);
      final p = await SharedPreferences.getInstance();
      await p.setBool('offlinePrepared', result.nativeVerified);
      if (mounted) setState(() => message = result.message);
    } catch (e) {
      if (mounted) setState(() => message = 'Efemeris kurulum hatası: $e');
    } finally {
      if (mounted) setState(() => installing = false);
    }
  }

  Future<void> calculate() async {
    final dir = await EphemerisStore.directory();
    if (!mounted) return;
    setState(() {
      data = null;
      message = '';
      try {
        final lat = double.parse(fields[3].text),
            lon = double.parse(fields[4].text);
        if (!lat.isFinite ||
            !lon.isFinite ||
            lat.abs() >= 90 ||
            lon.abs() > 180)
          throw FormatException('Koordinatlar geçersiz.');
        final t = utc();
        data = Ephemeris().calculate(
          t,
          lat,
          lon,
          system,
          mode: mode,
          path: dir.path,
          jplFile: jpl.text.trim(),
          ayanamsa: ayanamsa,
          nodeMode: nodeMode,
          meanHouses: meanHouses,
        );
        message = 'UTC: ${t.toIso8601String()} • ${mode.name}';
      } catch (e) {
        message = e.toString();
      }
    });
  }

  @override
  void dispose() {
    jpl.dispose();
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Astro Nova Pro • 0.56 R1')),
    body:
        data == null
            ? content()
            : ReportContext(
              profile: fields.first.text,
              birth: utc(),
              system: system,
              settings: data!.settings,
              orbs: orbs,
              child: content(),
            ),
  );
  Widget content() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      const Text('Doğum haritası (Natal)'),
      OutlinedButton(
        onPressed: () async {
          final city = await showCityAtlas(context);
          if (!mounted || city == null) return;
          setState(() {
            fields[2].text = city.zone;
            fields[3].text = city.lat.toString();
            fields[4].text = city.lon.toString();
            fields[6].clear();
            data = null;
            message = 'Seçilen yer: ${city.name}, ${city.country}';
          });
        },
        child: const Text('Dünya şehirleri atlası'),
      ),
      DropdownButton<String>(
        hint: const Text('Örnek şehir seç'),
        items:
            cities.keys
                .map((x) => DropdownMenuItem(value: x, child: Text(x)))
                .toList(),
        onChanged: (x) {
          if (x == null) return;
          final c = cities[x]!;
          setState(() {
            fields[3].text = '${c[0]}';
            fields[4].text = '${c[1]}';
            fields[2].text = '${c[2]}';
            fields[6].clear();
            data = null;
          });
        },
      ),
      DropdownButton<CivilCalendar>(
        value: calendar,
        items: const [
          DropdownMenuItem(
            value: CivilCalendar.gregorian,
            child: Text('Gregoryen takvim (modern)'),
          ),
          DropdownMenuItem(
            value: CivilCalendar.julian,
            child: Text('Jülyen takvim (eski tarih)'),
          ),
        ],
        onChanged: (v) {
          if (v != null)
            setState(() {
              calendar = v;
              data = null;
            });
        },
      ),
      for (var i = 0; i < fields.length; i++)
        TextField(
          controller: fields[i],
          decoration: InputDecoration(
            labelText: labels[i],
            hintText: i == 1 ? '08.11.1979 - 16:15' : null,
            helperText:
                i == 1
                    ? 'Gün.Ay.Yıl - Saat:Dakika (doğum yerindeki yerel saat).'
                    : null,
            helperMaxLines: 2,
          ),
          onChanged: (_) {
            if (data != null) setState(() => data = null);
          },
        ),
      DropdownButton<String>(
        value: system,
        items: const [
          DropdownMenuItem(value: 'P', child: Text('Placidus')),
          DropdownMenuItem(value: 'W', child: Text('Whole Sign')),
          DropdownMenuItem(value: 'E', child: Text('Equal')),
          DropdownMenuItem(value: 'K', child: Text('Koch')),
        ],
        onChanged:
            (v) => setState(() {
              system = v!;
              data = null;
            }),
      ),
      DropdownButton<EphemerisMode>(
        value: mode,
        items:
            EphemerisMode.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                .toList(),
        onChanged: (v) {
          if (v == null) return;
          setState(() {
            mode = v;
            data = null;
          });
          persist();
        },
      ),
      DropdownButton<String>(
        value: ayanamsa?.name ?? 'tropical',
        items: [
          const DropdownMenuItem(
            value: 'tropical',
            child: Text('Tropikal zodyak'),
          ),
          for (final a in Ayanamsa.values)
            DropdownMenuItem(
              value: a.name,
              child: Text('Sidereal • ${a.name}'),
            ),
        ],
        onChanged: (v) {
          if (v == null) return;
          setState(() {
            ayanamsa = Ayanamsa.values.where((a) => a.name == v).firstOrNull;
            data = null;
          });
          persist();
        },
      ),
      SwitchListTile(
        title: const Text('Solar Fire uyumlu evler'),
        subtitle: const Text(
          'Nutasyon hariç ev hesabı; tropikal Placidus ile doğrulandı.',
        ),
        value: meanHouses,
        onChanged: (v) {
          setState(() {
            meanHouses = v;
            data = null;
          });
          persist();
        },
      ),
      DropdownButton<LunarNodeMode>(
        value: nodeMode,
        items: const [
          DropdownMenuItem(
            value: LunarNodeMode.trueNode,
            child: Text('Gerçek Ay düğümü'),
          ),
          DropdownMenuItem(
            value: LunarNodeMode.meanNode,
            child: Text('Ortalama Ay düğümü'),
          ),
        ],
        onChanged: (v) {
          if (v == null) return;
          setState(() {
            nodeMode = v;
            data = null;
          });
          persist();
        },
      ),
      if (mode == EphemerisMode.jpl)
        TextField(
          controller: jpl,
          decoration: const InputDecoration(labelText: 'JPL dosya adı'),
          onChanged: (_) {
            setState(() => data = null);
            persist();
          },
        ),
      OutlinedButton(
        onPressed: () async {
          try {
            final dir = await EphemerisStore.directory();
            final messages = await EphemerisStore.importFiles(dir);
            if (mounted) setState(() => message = messages.join('\n'));
          } catch (e) {
            if (mounted) setState(() => message = '$e');
          }
        },
        child: const Text('Efemeris dosyalarını aktar'),
      ),
      OutlinedButton(
        onPressed:
            installing || preparing
                ? null
                : () async {
                  setState(() => installing = true);
                  try {
                    final result = await installOfflineEphemeris(repair: true);
                    if (mounted)
                      setState(() {
                        message = result;
                        data = null;
                      });
                  } catch (e) {
                    if (mounted) setState(() => message = 'Kurulum hatası: $e');
                  } finally {
                    if (mounted) setState(() => installing = false);
                  }
                },
        child: Text(
          installing ? 'Kuruluyor…' : 'Çevrimdışı efemeris paketini kur',
        ),
      ),
      const EphemerisDownloadPanel(),
      const SwephBridgePanel(),
      const Text(
        'Gezegen haritaları ve özel noktalar natal motor ve zodyak ayarını devralır. Katalog ve ufuk olayları Swiss hesaplama politikası kullanır.',
      ),
      FilledButton(
        onPressed: installing || preparing ? null : calculate,
        child: const Text('Haritayı hesapla'),
      ),
      OutlinedButton(onPressed: save, child: const Text('Yeni profil kaydet')),
      ExpansionTile(
        title: Text('Kayıtlı profiller (${profiles.length})'),
        children: [
          for (var i = 0; i < profiles.length; i++)
            ListTile(
              title: Text('${profiles[i]['fields'][0]}'),
              onTap: () {
                setState(() {
                  final values = profiles[i]['fields'] as List;
                  for (var j = 0; j < fields.length; j++) {
                    fields[j].text =
                        j == 1
                            ? displayBirthInput(values[j] as String)
                            : values[j] as String;
                  }
                  system = profiles[i]['system'] as String;
                  calendar =
                      profiles[i]['calendar'] == 'julian'
                          ? CivilCalendar.julian
                          : CivilCalendar.gregorian;
                  data = null;
                });
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  setState(() => profiles.removeAt(i));
                  persist();
                },
              ),
            ),
        ],
      ),
      Text(message),
      ExpansionTile(
        title: const Text('Açı orb ayarları'),
        children: [
          for (final a in orbs.keys)
            ListTile(
              title: Text('$a°'),
              subtitle: Slider(
                value: orbs[a]!,
                min: 0,
                max: 12,
                divisions: 24,
                label: '${orbs[a]}°',
                onChanged: (v) => setState(() => orbs[a] = v),
              ),
              trailing: Text('${orbs[a]}°'),
            ),
        ],
      ),
      const ReportArchive(),
      if (data != null) ...[
        ReportButton(
          'Natal',
          () => [
            chartText(data!),
            for (final a in aspects(data!.planets, orbs))
              '${a.a.name} – ${a.b.name} ${a.angle}° ${a.phase} Δ${a.orb}°',
          ].join('\n'),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.layers),
          label: const Text('Katmanlı harita ve kadranlar'),
          onPressed: () {
            final request = ChartRequest(
              data!,
              utc(),
              double.parse(fields[3].text),
              double.parse(fields[4].text),
              system,
              fields[0].text,
              orbs,
            );
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChartStudio(request)),
            );
          },
        ),
        SizedBox(
          height: 340,
          child: InteractiveViewer(
            child: CustomPaint(
              painter: Wheel(data!, aspects(data!.planets, orbs)),
            ),
          ),
        ),
        Text('ASC ${degree(data!.asc)}\nMC ${degree(data!.mc)}'),
        for (final p in data!.planets)
          ListTile(
            title: Text(p.name),
            subtitle: Text(
              '${degree(p.longitude)} • Ev ${houseOf(p.longitude, data!.houses)}',
            ),
            trailing: Text(
              '${p.speed.toStringAsFixed(3)}°/g ${p.speed < 0 ? 'R' : ''}',
            ),
          ),
        ExpansionTile(
          title: const Text('Ev başlangıçları'),
          children: [
            for (var i = 0; i < 12; i++)
              ListTile(
                title: Text('Ev ${i + 1}'),
                trailing: Text(degree(data!.houses[i])),
              ),
          ],
        ),
        GraphPanel(
          key: ValueKey(('GraphPanel', data, orbs.toString())),
          natal: data!,
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
          orbs: orbs,
        ),
        DynamicPanel(
          key: ValueKey(('DynamicPanel', data, orbs.toString())),
          natal: data!,
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
          orbs: orbs,
        ),
        ExtraPanel(
          key: ValueKey(('ExtraPanel', data, orbs.toString())),
          chart: data!,
          utc: utc(),
        ),
        CatalogPanel(
          key: ValueKey(('CatalogPanel', data, orbs.toString())),
          chart: data!,
          utc: utc(),
          latitude: double.parse(fields[3].text),
          longitude: double.parse(fields[4].text),
          system: system,
        ),
        MidpointPanel(
          key: ValueKey(('MidpointPanel', data, orbs.toString())),
          chart: data!,
        ),
        HamburgPanel(
          key: ValueKey(('HamburgPanel', data, orbs.toString())),
          chart: data!,
          utc: utc(),
        ),
        UranianLayersPanel(
          key: ValueKey(('UranianLayersPanel', data, orbs.toString())),
          natal: data!,
          birth: utc(),
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
        ),
        PrimaryPanel(
          key: ValueKey(('PrimaryPanel', data, orbs.toString())),
          chart: data!,
          birth: utc(),
          latitude: double.parse(fields[3].text),
        ),
        AlmutenPanel(
          key: ValueKey(('AlmutenPanel', data, orbs.toString())),
          chart: data!,
          birth: utc(),
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
        ),
        AccidentalPanel(
          key: ValueKey(('AccidentalPanel', data, orbs.toString())),
          chart: data!,
          utc: utc(),
          system: system,
        ),
        FigurisPanel(
          key: ValueKey(('FigurisPanel', data, orbs.toString())),
          chart: data!,
          birth: utc(),
          offsetMinutes: wallTime().difference(utc()).inMinutes,
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
        ),
        ProPanel(
          data: data!,
          orbs: orbs,
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
        ),
        PredictivePanel(
          key: ValueKey(('PredictivePanel', data, orbs.toString())),
          birth: utc(),
          natal: data!,
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
          orbs: orbs,
        ),
        RelationshipPanel(
          key: ValueKey(('RelationshipPanel', data, orbs.toString())),
          profile: fields[0].text,
          natal: data!,
          birth: utc(),
          lat: double.parse(fields[3].text),
          lon: double.parse(fields[4].text),
          system: system,
          orbs: orbs,
        ),
        const Text('Açılar'),
        for (final a in aspects(data!.planets, orbs))
          ListTile(
            title: Text('${a.a.name} – ${a.b.name}'),
            subtitle: Text('${a.angle}° • ${a.phase}'),
            trailing: Text('${a.orb.toStringAsFixed(2)}°'),
          ),
      ],
      SwitchListTile(
        title: const Text('İsteğe bağlı AI (henüz bağlı değil)'),
        value: ai,
        onChanged: (v) {
          setState(() => ai = v);
          persist();
        },
      ),
      const Text('Astrolojik yorumlar bilimsel öngörü değildir.'),
    ],
  );
}
