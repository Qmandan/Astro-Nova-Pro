import 'navigation.dart';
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
import 'dart:isolate';
import 'package:file_picker/file_picker.dart';
import 'profiles.dart';
export 'profiles.dart' show normalizeBirthInput, displayBirthInput;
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
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFDFC18A),
        onPrimary: Color(0xFF182438),
        secondary: Color(0xFFA6B4C9),
        surface: Color(0xFF192438),
        onSurface: Color(0xFFF1F4F8),
        surfaceContainer: Color(0xFF192438),
        outline: Color(0xFF65758C),
      ),
      scaffoldBackgroundColor: const Color(0xFF0E1523),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0E1523),
        foregroundColor: Color(0xFFF1F4F8),
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF192438),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF344359)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF192438),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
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
  List<String> birthParts() {
    final raw = fields[1].text;
    final normalized = normalizeBirthInput(raw);
    if (raw.startsWith(' ')) return ['', raw.trim()];
    final parts = normalized.split(' ');
    return [parts.first, parts.length == 2 ? parts.last : ''];
  }

  Widget birthPart(bool time) {
    final parts = birthParts();
    final value = parts.length == 2 ? parts[time ? 1 : 0] : '';
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(time ? Icons.schedule : Icons.calendar_today_outlined),
      title: Text(time ? 'Doğum saati' : 'Doğum tarihi'),
      subtitle: Text(value.isEmpty ? 'Seçiniz' : value),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        var draft = value;
        final result = await showDialog<String>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(time ? 'Doğum saati' : 'Doğum tarihi'),
            content: TextFormField(
              initialValue: value,
              onChanged: (v) => draft = v,
              autofocus: true,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: time ? 'Saat:Dakika (24 saat)' : 'Yıl-Ay-Gün',
                hintText: time ? '14:35' : '1985-05-15',
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx),
                  child: const Text('İptal')),
              FilledButton(onPressed: () => Navigator.pop(ctx, draft.trim()),
                  child: const Text('Tamam')),
            ],
          ),
        );
        if (!mounted || result == null) return;
        final current = birthParts();
        final date = time ? current.first : result;
        final clock = time ? result : (current.length == 2 ? current.last : '');
        setState(() {
          fields[1].text = '$date $clock';
          invalidate();
        });
      },
    );
  }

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
  ProfileBook book = ProfileBook([], null);
  bool locked = true, writing = false, starsOnly = false;
  String query = '';
  final group = TextEditingController();
  final requests = Revision();
  BirthInput get input =>
      BirthInput(fields.map((e) => e.text).toList(), calendar, historicalTime);
  DateTime wallTime() => input.wallTime();
  DateTime utc() => input.utc();
  void invalidate() {
    requests.next();
    data = null;
    message = '';
  }

  void fill() {
    final row = book.current;
    for (var i = 0; i < fields.length; i++) {
      final v =
          row == null
              ? (i == 2 ? 'Europe/Istanbul' : '')
              : row['fields'][i] as String;
      fields[i].text = i == 1 ? displayBirthInput(v) : v;
    }
    group.text = row?['group'] ?? '';
    system = row?['system'] ?? 'P';
    calendar = CivilCalendar.values.byName(row?['calendar'] ?? 'gregorian');
    invalidate();
  }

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
          book = ProfileBook.read(p);
          fill();
          locked = false;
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

    await p.setBool('ai', ai);
    await p.setBool('meanHouses', meanHouses);
    await p.setString('engine', mode.name);
    await p.setString('jplFile', jpl.text);
    await p.setString('ayanamsa', ayanamsa?.name ?? 'tropical');
    await p.setString('nodeMode', nodeMode.name);
  }

  Future<void> updateBook(ProfileBook next, {bool reload = true}) async {
    if (locked || writing) return;
    setState(() => writing = true);
    try {
      await next.write(await SharedPreferences.getInstance());
      if (mounted)
        setState(() {
          book = next;
          if (reload) fill();
          message = 'Profil listesi güncellendi.';
        });
    } catch (_) {
      if (mounted) setState(() => message = 'Profil listesi yazılamadı.');
    } finally {
      if (mounted) setState(() => writing = false);
    }
  }

  void save() {
    try {
      input.validate();
      updateBook(book.upsert(input, system, group.text.trim()));
    } on FormatException catch (e) {
      setState(() => message = e.message);
    }
  }

  Future<void> restore() async {
    final original = book;
    try {
      final file = await FilePicker.platform.pickFiles(
        withData: true,
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (file == null || !mounted || book != original) return;
      final bytes = file.files.single.bytes!;
      if (bytes.length > 10000000) throw const FormatException();
      final next = book.merge(utf8.decode(bytes), historicalTime);
      await updateBook(next, reload: next.active != book.active);
    } catch (_) {
      if (mounted)
        setState(
          () =>
              message =
                  'Geçersiz veya çakışan yedek. Mevcut profiller korundu.',
        );
    }
  }

  Future<void> remove(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Profil ve kişisel not silinsin mi?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Vazgeç'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Sil'),
              ),
            ],
          ),
    );
    if (ok == true && mounted)
      await updateBook(book.remove(id), reload: id == book.active);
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
    setState(invalidate);
    final token = requests.next();
    try {
      final t = utc(),
          lat = double.parse(fields[3].text),
          lon = double.parse(fields[4].text),
          house = system;
      if (!lat.isFinite || !lon.isFinite || lat.abs() >= 90 || lon.abs() > 180)
        throw const FormatException('Koordinatlar geçersiz.');
      final dir = await EphemerisStore.directory();
      if (!mounted || !requests.accept(token)) return;
      final settings = EngineSettings(
        mode: mode,
        path: dir.path,
        jplFile: jpl.text.trim(),
        ayanamsa: ayanamsa,
        nodeMode: nodeMode,
        meanHouses: meanHouses,
      );
      final result = await natalWorker(settings, t, lat, lon, house);
      if (mounted && requests.accept(token))
        setState(() {
          data = result;
          message = 'UTC $t • ${mode.name}';
        });
    } catch (e) {
      if (mounted && requests.accept(token))
        setState(() => message = e.toString());
    }
  }

  @override
  void dispose() {
    group.dispose();
    jpl.dispose();
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  Section section = Section.home;
  void go(Section next) {
    if (!next.available || writing) return;
    setState(() {
      section = next;
      query = '';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        section == Section.home ? 'Astro Nova Pro' : section.label,
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        IconButton(
          tooltip: 'Ayarlar',
          onPressed: () => go(Section.settings),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    bottomNavigationBar: ShortcutsBar(section, go),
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
    key: ValueKey(section),
    padding: const EdgeInsets.all(16),
    children: [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.account_circle_outlined),
        title: Text(
          fields.first.text.isEmpty
              ? 'Profil seç veya oluştur'
              : fields.first.text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${book.active == null ? "Taslak" : "Aktif profil"} • ${mode.name} • ${ayanamsa?.name ?? "Tropikal"} • $system',
        ),
        onTap: () => go(Section.profiles),
      ),
      if (preparing) const LinearProgressIndicator(),
      if (message.isNotEmpty) Text(message),
      if (section == Section.home) ModuleMenu(go),
      if (section == Section.profiles) ...[
        OutlinedButton(
          onPressed: () async {
            final city = await showCityAtlas(context);
            if (!mounted || city == null) return;
            setState(() {
              fields[2].text = city.zone;
              fields[3].text = city.lat.toString();
              fields[4].text = city.lon.toString();
              fields[6].clear();
              invalidate();
              message = 'Seçilen yer: ${city.name}, ${city.country}';
            });
          },
          child: const Text('Dünya şehirleri atlası'),
        ),
        DropdownButton<String>(
          isExpanded: true,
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
              invalidate();
            });
          },
        ),
        DropdownButton<CivilCalendar>(
          isExpanded: true,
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
                invalidate();
              });
          },
        ),
        for (var i = 0; i < fields.length; i++)
          if (i == 1) ...[
            birthPart(false),
            birthPart(true),
          ] else
            TextField(
              controller: fields[i],
              decoration: InputDecoration(labelText: labels[i]),
              onChanged: (_) => setState(invalidate),
            ),
        DropdownButton<String>(
          isExpanded: true,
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
                invalidate();
              }),
        ),
        FilledButton(
          onPressed: installing || preparing ? null : calculate,
          child: const Text('Haritayı hesapla'),
        ),
        TextField(
          controller: group,
          decoration: const InputDecoration(labelText: 'Kişi grubu'),
        ),
        if (locked)
          const Text('Profil deposu hazır değil. Mevcut kayıtlar korunuyor.')
        else
          AbsorbPointer(
            absorbing: writing,
            child: Column(
              children: [
                if (writing) const LinearProgressIndicator(),
                Wrap(
                  children: [
                    FilledButton(
                      onPressed: save,
                      child: Text(
                        book.active == null
                            ? 'Yeni profil kaydet'
                            : 'Profili güncelle',
                      ),
                    ),
                    TextButton(
                      onPressed: () => updateBook(ProfileBook(book.rows, null)),
                      child: const Text('Yeni kişi'),
                    ),
                    if (book.active != null)
                      TextButton(
                        onPressed: () => setState(fill),
                        child: const Text('Düzenlemeyi geri al'),
                      ),
                  ],
                ),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Ad veya grup ara',
                  ),
                  onChanged: (v) => setState(() => query = v),
                ),
                SwitchListTile(
                  title: const Text('Yalnızca favoriler'),
                  value: starsOnly,
                  onChanged: (v) => setState(() => starsOnly = v),
                ),
                for (final row in book.search(query, starsOnly))
                  ListTile(
                    selected: row['id'] == book.active,
                    title: Text(row['fields'][0]),
                    subtitle: Text(row['group']),
                    onTap: () => updateBook(ProfileBook(book.rows, row['id'])),
                    leading: IconButton(
                      tooltip: 'Favori',
                      icon: Icon(
                        row['favorite'] ? Icons.star : Icons.star_border,
                      ),
                      onPressed:
                          () =>
                              updateBook(book.toggle(row['id']), reload: false),
                    ),
                    trailing: IconButton(
                      tooltip: 'Sil',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => remove(row['id']),
                    ),
                  ),
                const Text(
                  'JSON yedeği kişisel notlar dahil profil bilgilerini açık metin içerir. Güvenli bir konum seçin.',
                ),
                Wrap(
                  children: [
                    TextButton(
                      onPressed: () async {
                        try {
                          await exportText(
                            'astro-profiles.json',
                            book.encode(),
                          );
                        } catch (_) {
                          if (mounted)
                            setState(() => message = 'Yedek yazılamadı.');
                        }
                      },
                      child: const Text('Yedekle'),
                    ),
                    TextButton(
                      onPressed: restore,
                      child: const Text('Yedekten ekle'),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
      if (section == Section.settings) ...[
        DropdownButton<EphemerisMode>(
          isExpanded: true,
          value: mode,
          items:
              EphemerisMode.values
                  .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
                  .toList(),
          onChanged: (v) {
            if (v == null) return;
            setState(() {
              mode = v;
              invalidate();
            });
            persist();
          },
        ),
        DropdownButton<String>(
          isExpanded: true,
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
              invalidate();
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
              invalidate();
            });
            persist();
          },
        ),
        DropdownButton<LunarNodeMode>(
          isExpanded: true,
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
              invalidate();
            });
            persist();
          },
        ),
        if (mode == EphemerisMode.jpl)
          TextField(
            controller: jpl,
            decoration: const InputDecoration(labelText: 'JPL dosya adı'),
            onChanged: (_) {
              setState(invalidate);
              persist();
            },
          ),
        OutlinedButton(
          onPressed: () async {
            try {
              final dir = await EphemerisStore.directory();
              final messages = await EphemerisStore.importFiles(dir);
              if (mounted)
                setState(() {
                  invalidate();
                  message = messages.join('\n');
                });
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
                      final result = await installOfflineEphemeris(
                        repair: true,
                      );
                      if (mounted)
                        setState(() {
                          invalidate();
                          message = result;
                        });
                    } catch (e) {
                      if (mounted)
                        setState(() => message = 'Kurulum hatası: $e');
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
        SwitchListTile(
          title: const Text('İsteğe bağlı AI (henüz bağlı değil)'),
          value: ai,
          onChanged: (v) {
            setState(() => ai = v);
            persist();
          },
        ),
      ],
      if (section == Section.reports) ...[
        const Text(
          'Raporu ilgili modülde açıp Kaydet ile arşivleyin. Kaydedilen raporlar tüm profilleri kapsar.',
        ),
        const ReportArchive(),
      ],
      if (data == null &&
          ![
            Section.home,
            Section.settings,
            Section.profiles,
          ].contains(section)) ...[
        if (fields[1].text.isEmpty)
          FilledButton(
            onPressed: () => go(Section.profiles),
            child: const Text('Profil bilgilerini gir'),
          )
        else
          FilledButton(
            onPressed: installing || preparing ? null : calculate,
            child: const Text('Haritayı hesapla'),
          ),
      ],
      if (data != null) ...[
        if (section == Section.profiles)
          FilledButton(
            onPressed: () => go(Section.natal),
            child: const Text('Haritayı göster'),
          ),
        if ([Section.natal, Section.reports].contains(section))
          ReportButton(
            'Natal',
            () => [
              chartText(data!),
              for (final a in aspects(data!.planets, orbs))
                '${a.a.name} – ${a.b.name} ${a.angle}° ${a.phase} Δ${a.orb}°',
            ].join('\n'),
          ),

        if ([
          Section.natal,
          Section.forecast,
          Section.uranian,
        ].contains(section))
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

        if (section == Section.natal) ...[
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
          const Text('Açılar'),
          for (final a in aspects(data!.planets, orbs))
            ListTile(
              title: Text('${a.a.name} – ${a.b.name}'),
              subtitle: Text('${a.angle}° • ${a.phase}'),
              trailing: Text('${a.orb.toStringAsFixed(2)}°'),
            ),
        ],
        if (section == Section.charts)
          GraphPanel(
            key: ValueKey(('GraphPanel', data, orbs.toString())),
            natal: data!,
            lat: double.parse(fields[3].text),
            lon: double.parse(fields[4].text),
            system: system,
            orbs: orbs,
          ),

        if ([Section.reports, Section.forecast].contains(section))
          DynamicPanel(
            key: ValueKey(('DynamicPanel', data, orbs.toString())),
            natal: data!,
            lat: double.parse(fields[3].text),
            lon: double.parse(fields[4].text),
            system: system,
            orbs: orbs,
          ),

        if (section == Section.catalog)
          ExtraPanel(
            key: ValueKey(('ExtraPanel', data, orbs.toString())),
            chart: data!,
            utc: utc(),
          ),

        if (section == Section.events)
          const Text(
            'Katalogdan sabit yıldız seçip hesaplayın. Yıldız olayları ve ufuk analizleri sonuçların altında açılır.',
          ),
        if ([Section.catalog, Section.events].contains(section))
          CatalogPanel(
            key: ValueKey(('CatalogPanel', data, orbs.toString())),
            chart: data!,
            utc: utc(),
            latitude: double.parse(fields[3].text),
            longitude: double.parse(fields[4].text),
            system: system,
          ),

        if (section == Section.uranian) ...[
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
        ],
        if (section == Section.forecast) ...[
          const Text('Dönüşler ve yöneltmeler'),
          PredictivePanel(
            key: ValueKey(('PredictivePanel', data, orbs.toString())),
            birth: utc(),
            natal: data!,
            lat: double.parse(fields[3].text),
            lon: double.parse(fields[4].text),
            system: system,
            orbs: orbs,
          ),
          PrimaryPanel(
            key: ValueKey(('PrimaryPanel', data, orbs.toString())),
            chart: data!,
            birth: utc(),
            latitude: double.parse(fields[3].text),
          ),
        ],
        if (section == Section.advanced) ...[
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
        ],
        if (section == Section.relationship)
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
      ],
      const Text('Astrolojik yorumlar bilimsel öngörü değildir.'),
    ],
  );
}

Future<ChartData> natalWorker(
  EngineSettings settings,
  DateTime t,
  double lat,
  double lon,
  String system,
) => Isolate.run(() => settings.calculate(Ephemeris(), t, lat, lon, system));
