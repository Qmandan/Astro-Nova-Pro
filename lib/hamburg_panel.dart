import 'reports.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ephemeris.dart';
import 'ephemeris_store.dart';
import 'hamburg.dart';
import 'midpoints.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
import 'uranian_formula_panel.dart';
import 'uranian_factor.dart';

class HamburgPanel extends StatefulWidget {
  final ChartData chart;
  final DateTime utc;
  const HamburgPanel({super.key, required this.chart, required this.utc});
  @override
  State<HamburgPanel> createState() => _HamburgPanelState();
}

class _HamburgPanelState extends State<HamburgPanel> {
  HamburgResult? result;
  String message = '';
  double dial = 90, orb = 1;
  int target = 0;
  int generation = 0;
  int resultPage = 0;
  static const resultPageSize = 100;
  final selectedHamburg = hamburgNames.toSet();
  final excludedBase = <String>{};
  final selectedAsteroids = <int>{};
  final customAsteroids = <int>{};
  final hiddenAsteroids = <int>{};
  String asteroidSearch = '';
  Future<bool> confirmCatalog(String title) async =>
      await showDialog<bool>(
        context: context,
        builder:
            (ctx) => AlertDialog(
              title: Text(title),
              content: const Text(
                'Mevcut katalog ve asteroit seçimleri değişecek.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('İptal'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Onayla'),
                ),
              ],
            ),
      ) ??
      false;
  Future<void> importCatalog() async {
    String raw = '';
    bool replace = false;
    final accepted = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, refresh) => AlertDialog(
                  title: const Text('Asteroit listesi aktar'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        maxLines: 5,
                        onChanged: (v) => raw = v,
                        decoration: const InputDecoration(
                          hintText: '433, 16, 80, 1181',
                        ),
                      ),
                      CheckboxListTile(
                        title: const Text('Mevcut kataloğu değiştir'),
                        value: replace,
                        onChanged: (v) => refresh(() => replace = v == true),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('İptal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Aktar'),
                    ),
                  ],
                ),
          ),
    );
    if (!mounted || accepted != true) return;
    final tokens = raw.trim().split(RegExp(r'[,;\s]+'));
    final numbers = tokens.map(int.tryParse).toList();
    if (numbers.any((n) => n == null || n < 1 || n > 1999990000)) {
      setState(() => message = 'Geçersiz numara: hiçbir kayıt değiştirilmedi.');
      return;
    }
    if (replace) {
      final ok = await confirmCatalog('Katalog değiştirilsin mi?');
      if (!mounted || !ok) return;
    }
    changeSelection(() {
      if (replace) {
        hiddenAsteroids.addAll(asteroidNames.keys);
        customAsteroids.clear();
        selectedAsteroids.clear();
      }
      for (final n in numbers.whereType<int>()) {
        hiddenAsteroids.remove(n);
        if (!asteroidNames.containsKey(n)) customAsteroids.add(n);
        selectedAsteroids.add(n);
      }
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  Future<void> exportCatalog() async {
    final ids = availableAsteroids.keys.toList()..sort();
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Katalog numaraları'),
            content: SingleChildScrollView(
              child: SelectableText(ids.join(', ')),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Kapat'),
              ),
            ],
          ),
    );
  }

  void hideAsteroid(int n) {
    changeSelection(() {
      if (asteroidNames.containsKey(n)) hiddenAsteroids.add(n);
      customAsteroids.remove(n);
      selectedAsteroids.remove(n);
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  Future<void> resetCatalog() async {
    final ok = await confirmCatalog('Hazır katalog geri yüklensin mi?');
    if (!mounted || !ok) return;
    changeSelection(() {
      hiddenAsteroids.clear();
      customAsteroids.clear();
      selectedAsteroids.clear();
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  Future<void> clearCatalog() async {
    final ok = await confirmCatalog('Katalog boşaltılsın mı?');
    if (!mounted || !ok) return;
    changeSelection(() {
      hiddenAsteroids.addAll(asteroidNames.keys);
      customAsteroids.clear();
      selectedAsteroids.clear();
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  Map<int, String> get availableAsteroids => {
    for (final e in asteroidNames.entries)
      if (!hiddenAsteroids.contains(e.key)) e.key: e.value,
    for (final n in customAsteroids) n: asteroid(n).name,
  };
  Future<void> addAsteroid() async {
    String input = '';
    final n = await showDialog<int>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Numarayla asteroit ekle'),
            content: TextField(
              keyboardType: TextInputType.number,
              onChanged: (v) => input = v,
              decoration: const InputDecoration(labelText: 'Asteroit numarası'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('İptal'),
              ),
              TextButton(
                onPressed: () {
                  final value = int.tryParse(input.trim());
                  Navigator.pop(ctx, value ?? 0);
                },
                child: const Text('Ekle'),
              ),
            ],
          ),
    );
    if (!mounted || n == null) return;
    if (n < 1 || n > 1999990000) {
      setState(() => message = 'Geçersiz asteroit numarası');
      return;
    }
    changeSelection(() {
      hiddenAsteroids.remove(n);
      if (!asteroidNames.containsKey(n)) customAsteroids.add(n);
      selectedAsteroids.add(n);
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  CatalogReport? asteroidReport;
  int asteroidGeneration = 0;
  Future<void> loadAsteroids() async {
    final request = ++asteroidGeneration;
    final utc = widget.utc;
    final entries = selectedAsteroids.map(asteroid).toList();
    try {
      final dir = await EphemerisStore.directory();
      final report = calculateCatalog(utc, dir.path, entries);
      if (mounted && request == asteroidGeneration)
        setState(() {
          asteroidReport = report;
          target = 0;
          resultPage = 0;
        });
    } catch (e) {
      if (mounted && request == asteroidGeneration)
        setState(() => message = 'Asteroit hesaplama hatası: $e');
    }
  }

  void selectAsteroid(int n, bool enabled) {
    changeSelection(() {
      if (enabled) {
        selectedAsteroids.add(n);
      } else {
        selectedAsteroids.remove(n);
      }
      asteroidGeneration++;
      asteroidReport = null;
    });
  }

  bool selectionReady = false;
  Future<void> pendingSave = Future<void>.value();
  @override
  void initState() {
    super.initState();
    restoreSelection();
  }

  Future<void> restoreSelection() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('uranian.hamburg.selection.v1');
      final excluded = prefs.getStringList('uranian.base.excluded.v1');
      if (!mounted) return;
      setState(() {
        excludedBase.clear();
        excludedBase.addAll(excluded ?? <String>[]);
        hiddenAsteroids.clear();
        hiddenAsteroids.addAll(
          (prefs.getStringList('uranian.hidden.asteroids.v1') ?? <String>[])
              .map(int.tryParse)
              .whereType<int>()
              .where(asteroidNames.containsKey),
        );
        customAsteroids.clear();
        customAsteroids.addAll(
          (prefs.getStringList('uranian.custom.asteroids.v1') ?? <String>[])
              .map(int.tryParse)
              .whereType<int>()
              .where(
                (n) =>
                    n >= 1 && n <= 1999990000 && !asteroidNames.containsKey(n),
              ),
        );
        selectedAsteroids.clear();
        selectedAsteroids.addAll(
          (prefs.getStringList('uranian.asteroids.v1') ?? <String>[])
              .map(int.tryParse)
              .whereType<int>()
              .where(availableAsteroids.containsKey),
        );
        if (saved != null) {
          selectedHamburg.clear();
          selectedHamburg.addAll(saved.where(hamburgNames.contains));
        }
        selectionReady = true;
        target = 0;
        resultPage = 0;
      });
    } catch (e) {
      if (mounted) setState(() => message = 'Gösterge seçimi okunamadı: $e');
    }
  }

  void changeSelection(void Function() change) {
    setState(() {
      change();
      target = 0;
      resultPage = 0;
    });
    final snapshot = hamburgNames.where(selectedHamburg.contains).toList();
    final baseSnapshot = excludedBase.toList();
    final asteroidSnapshot = selectedAsteroids.map((n) => '$n').toList();
    final customSnapshot = customAsteroids.map((n) => '$n').toList();
    final hiddenSnapshot = hiddenAsteroids.map((n) => '$n').toList();
    pendingSave = pendingSave.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (!await prefs.setStringList(
          'uranian.hamburg.selection.v1',
          snapshot,
        ))
          throw StateError('Kayıt başarısız');
        if (!await prefs.setStringList(
          'uranian.base.excluded.v1',
          baseSnapshot,
        ))
          throw StateError('Temel gösterge kaydı başarısız');
        if (!await prefs.setStringList(
          'uranian.hidden.asteroids.v1',
          hiddenSnapshot,
        ))
          throw StateError('Katalog kaydı başarısız');
        if (!await prefs.setStringList(
          'uranian.custom.asteroids.v1',
          customSnapshot,
        ))
          throw StateError('Özel katalog kaydı başarısız');
        if (!await prefs.setStringList(
          'uranian.asteroids.v1',
          asteroidSnapshot,
        ))
          throw StateError('Asteroit kaydı başarısız');
      } catch (e) {
        if (mounted)
          setState(() => message = 'Gösterge seçimi kaydedilemedi: $e');
      }
    });
  }

  @override
  void didUpdateWidget(covariant HamburgPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.utc != widget.utc || oldWidget.chart != widget.chart) {
      generation++;
      asteroidGeneration++;
      asteroidReport = null;
      result = null;
      target = 0;
      resultPage = 0;
      message = '';
    }
  }

  Future<void> load() async {
    final request = ++generation;
    final utc = widget.utc;
    try {
      final dir = await EphemerisStore.directory();
      final r = hamburgPoints(utc, dir.path);
      if (mounted && request == generation)
        setState(() {
          result = r;
          target = 0;
          resultPage = 0;
          message = '';
        });
    } catch (e) {
      if (mounted && request == generation) setState(() => message = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.chart.settings.ayanamsa != null)
      return const ExpansionTile(
        title: Text('Hamburg astrolojisi'),
        children: [
          ListTile(
            title: Text('Tropikal harita gerekli'),
            subtitle: Text(
              'Sidereal Hamburg faktörleri ve Aries referansı doğrulanana kadar bu hesaplama kapalıdır. Koordinat sistemleri karıştırılmaz.',
            ),
          ),
        ],
      );
    if (!selectionReady)
      return ExpansionTile(
        title: const Text('Hamburg astrolojisi'),
        children: [
          Text(message.isEmpty ? 'Gösterge seçimleri yükleniyor…' : message),
          if (message.isNotEmpty)
            TextButton(
              onPressed: restoreSelection,
              child: const Text('Tekrar dene'),
            ),
        ],
      );
    final base = [
      ...widget.chart.planets,
      Planet('Aries', 0, 0),
      Planet('ASC', widget.chart.asc, 0),
      Planet('MC', widget.chart.mc, 0),
    ];
    final points = [
      ...base.where((p) => !excludedBase.contains(p.name)),
      ...?(result?.points.where((p) => selectedHamburg.contains(p.name))),
      ...?(asteroidReport?.positions
          .where((p) => selectedAsteroids.contains(p.entry.number))
          .map(
            (p) => Planet(
              '${p.entry.name} (${p.entry.number})',
              p.longitude,
              p.speed,
              latitude: p.latitude,
            ),
          )),
    ];
    final factors = [
      for (final p in base.where((p) => !excludedBase.contains(p.name)))
        UranianFactor(
          UranianFactorId(
            UranianLayer.natal,
            ['Aries', 'ASC', 'MC'].contains(p.name)
                ? UranianFactorKind.personalPoint
                : UranianFactorKind.planet,
            p.name,
          ),
          p.name,
          p.longitude,
        ),
      for (final p
          in result?.points.where((p) => selectedHamburg.contains(p.name)) ??
              <Planet>[])
        if (p.longitude.isFinite)
          UranianFactor(
            UranianFactorId(
              UranianLayer.natal,
              UranianFactorKind.hamburg,
              p.name,
            ),
            p.name,
            p.longitude,
          ),
      for (final p
          in asteroidReport?.positions.where(
                (p) => selectedAsteroids.contains(p.entry.number),
              ) ??
              <CatalogPosition>[])
        if (p.longitude.isFinite)
          UranianFactor(
            UranianFactorId(
              UranianLayer.natal,
              UranianFactorKind.asteroid,
              '${p.entry.number}',
            ),
            '${p.entry.name} (${p.entry.number})',
            p.longitude,
          ),
    ];
    final labels = {for (final f in factors) f.id.key: f.label};
    final legacy = <String, String>{};
    final ambiguous = <String>{};
    for (final f in factors) {
      if (legacy.containsKey(f.label)) {
        ambiguous.add(f.label);
      } else {
        legacy[f.label] = f.id.key;
      }
    }
    for (final label in ambiguous) {
      legacy.remove(label);
    }
    final t =
        points.isEmpty ? null : points[target < points.length ? target : 0];
    final hamburgIncomplete = selectedHamburg.any(
      (name) =>
          result == null ||
          result!.errors.containsKey(name) ||
          !result!.points.any((p) => p.name == name && p.longitude.isFinite),
    );
    final asteroidIncomplete =
        selectedAsteroids.isNotEmpty &&
        (asteroidReport == null ||
            asteroidReport!.errors.isNotEmpty ||
            asteroidReport!.positions.length != selectedAsteroids.length);
    final incomplete = hamburgIncomplete || asteroidIncomplete;
    final hits =
        t == null || incomplete
            ? <PlanetPicture>[]
            : matchingPlanetPictures(points, t, dial, orb);
    final pageCount = (hits.length + resultPageSize - 1) ~/ resultPageSize;
    final page =
        pageCount == 0 ? 0 : resultPage.clamp(0, pageCount - 1).toInt();
    return ExpansionTile(
      title: const Text('Hamburg astrolojisi'),
      children: [
        if (result != null)
          ReportButton(
            'Hamburg • Moshier • $dial° • orb $orb°',
            () => [
              positions(points),
              if (incomplete)
                'Eksik veri • resimler hesaplanmadı. ${result!.errors} ${asteroidReport?.errors ?? ""}',
              if (t != null)
                for (final p in hits)
                  '${t.name} = ${p.a.name} + ${p.b.name} − ${p.c.name} Δ${dialDistance(t.longitude, p.longitude, dial)}°',
            ].join('\n'),
          ),
        const Text(
          'Varsayımsal göstergeler • Moshier tabanlı ayrı hesaplama • bilimsel gök cismi değildir.',
        ),
        OutlinedButton(
          onPressed: load,
          child: const Text('Sekiz Hamburg göstergesini hesapla'),
        ),
        Text(message),
        ExpansionTile(
          title: Text('Asteroitler (${selectedAsteroids.length} seçili)'),
          children: [
            OutlinedButton(
              onPressed: addAsteroid,
              child: const Text('Numarayla asteroit ekle'),
            ),
            TextField(
              decoration: const InputDecoration(
                labelText: 'İsim veya numara ara',
              ),
              onChanged:
                  (v) =>
                      setState(() => asteroidSearch = v.trim().toLowerCase()),
            ),
            Wrap(
              children: [
                TextButton(
                  onPressed: importCatalog,
                  child: const Text('Liste aktar'),
                ),
                TextButton(
                  onPressed: exportCatalog,
                  child: const Text('Listeyi dışa aktar'),
                ),
                TextButton(
                  onPressed: clearCatalog,
                  child: const Text('Kataloğu boşalt'),
                ),
                TextButton(
                  onPressed: resetCatalog,
                  child: const Text('Hazır kataloğu geri yükle'),
                ),
              ],
            ),
            for (final e in availableAsteroids.entries.where(
              (e) =>
                  e.value.toLowerCase().contains(asteroidSearch) ||
                  '${e.key}'.contains(asteroidSearch),
            ))
              Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      title: Text('${e.value} (${e.key})'),
                      value: selectedAsteroids.contains(e.key),
                      onChanged: (v) => selectAsteroid(e.key, v == true),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Katalogdan kaldır',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => hideAsteroid(e.key),
                  ),
                ],
              ),
            OutlinedButton(
              onPressed: selectedAsteroids.isEmpty ? null : loadAsteroids,
              child: const Text('Seçilen asteroitleri hesapla'),
            ),
            for (final e in asteroidReport?.errors.values ?? <String>[])
              Text(e),
            if (asteroidIncomplete)
              const Text(
                'Seçili asteroitlerin tamamı hesaplanmadan denklem sonucu verilmez.',
              ),
          ],
        ),
        ExpansionTile(
          title: const Text('Temel gezegenler ve kişisel noktalar'),
          children: [
            for (final p in base)
              CheckboxListTile(
                title: Text(p.name),
                value: !excludedBase.contains(p.name),
                onChanged:
                    (v) => changeSelection(() {
                      if (v == true) {
                        excludedBase.remove(p.name);
                      } else {
                        excludedBase.add(p.name);
                      }
                    }),
              ),
            TextButton(
              onPressed: () => changeSelection(() => excludedBase.clear()),
              child: const Text('Tüm temel göstergeleri seç'),
            ),
          ],
        ),
        for (final name in hamburgNames)
          CheckboxListTile(
            title: Text(name),
            value: selectedHamburg.contains(name),
            onChanged:
                (v) => changeSelection(() {
                  if (v == true) {
                    selectedHamburg.add(name);
                  } else {
                    selectedHamburg.remove(name);
                  }
                }),
          ),
        Wrap(
          children: [
            TextButton(
              onPressed:
                  () => changeSelection(
                    () => selectedHamburg.addAll(hamburgNames),
                  ),
              child: const Text('Varsayılana dön'),
            ),
            TextButton(
              onPressed: () => changeSelection(() => selectedHamburg.clear()),
              child: const Text('Tümünü kaldır'),
            ),
          ],
        ),
        for (final p in result?.points ?? <Planet>[])
          ListTile(
            title: Text(p.name),
            trailing: Text('${p.longitude.toStringAsFixed(4)}°'),
          ),
        for (final e in result?.errors.entries ?? <MapEntry<String, String>>[])
          Text('${e.key}: ${e.value}'),
        DropdownButton<double>(
          value: dial,
          items:
              [11.25, 22.5, 45.0, 90.0, 180.0, 360.0]
                  .map((d) => DropdownMenuItem(value: d, child: Text('$d°')))
                  .toList(),
          onChanged:
              (d) => setState(() {
                dial = d!;
                resultPage = 0;
              }),
        ),
        if (points.isEmpty) const Text('Hesaplama için gösterge seçin.'),
        if (points.isNotEmpty)
          DropdownButton<int>(
            value: target < points.length ? target : 0,
            items: List.generate(
              points.length,
              (i) => DropdownMenuItem(value: i, child: Text(points[i].name)),
            ),
            onChanged:
                (i) => setState(() {
                  target = i!;
                  resultPage = 0;
                }),
          ),
        Text('Orb: ${orb.toStringAsFixed(2)}°'),
        Slider(
          value: orb,
          min: 0,
          max: 3,
          divisions: 60,
          onChanged:
              (v) => setState(() {
                orb = v;
                resultPage = 0;
              }),
        ),
        if (hamburgIncomplete)
          const Text(
            'Seçili Hamburg göstergelerinin tamamını hesaplayın. Eksik veriyle sonuç verilmez.',
          ),
        if (!incomplete && points.isNotEmpty)
          UranianFormulaPanel(
            positions: uranianFactorPositions(factors),
            factorLabels: labels,
            legacyIds: legacy,
          ),
        if (!incomplete) Text('${hits.length} gezegen resmi'),
        if (!incomplete && pageCount > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Önceki sayfa',
                onPressed:
                    page == 0
                        ? null
                        : () => setState(() => resultPage = page - 1),
                icon: const Icon(Icons.chevron_left),
              ),
              Text('${page + 1} / $pageCount'),
              IconButton(
                tooltip: 'Sonraki sayfa',
                onPressed:
                    page + 1 >= pageCount
                        ? null
                        : () => setState(() => resultPage = page + 1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        if (t != null)
          for (final p in hits.skip(page * resultPageSize).take(resultPageSize))
            ListTile(
              title: Text(
                '${t.name} = ${p.a.name} + ${p.b.name} − ${p.c.name}',
              ),
              trailing: Text(
                '${dialDistance(t.longitude, p.longitude, dial).toStringAsFixed(3)}°',
              ),
            ),
      ],
    );
  }
}
