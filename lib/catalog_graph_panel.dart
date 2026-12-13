import 'graph_ephemeris.dart';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'catalog.dart';
import 'catalog_engine.dart';
import 'catalog_graph.dart';
import 'ephemeris.dart';
import 'graph_panel.dart';

class CatalogGraphPanel extends StatefulWidget {
  final CatalogReport report;
  final ChartData natal;
  final String path;
  const CatalogGraphPanel({
    super.key,
    required this.report,
    required this.natal,
    required this.path,
  });
  @override
  State<CatalogGraphPanel> createState() => _CatalogGraphState();
}

class _CatalogGraphState extends State<CatalogGraphPanel> {
  final start = TextEditingController(
        text: DateTime.now().toUtc().toIso8601String(),
      ),
      end = TextEditingController(
        text:
            DateTime.now()
                .toUtc()
                .add(const Duration(days: 30))
                .toIso8601String(),
      );
  final selected = <String>{};
  List<CatalogEntry> plotted = [];
  CatalogGraphResult? result;
  bool busy = false, refs = true, extraRefs = true;
  num dial = 90;
  int hours = 6;
  String error = '';
  void clearScan() {
    result = null;
    error = '';
  }

  @override
  void dispose() {
    start.dispose();
    end.dispose();
    super.dispose();
  }

  Future<void> run() async {
    setState(() {
      busy = true;
      error = '';
      result = null;
    });
    try {
      final a = DateTime.parse(start.text),
          b = DateTime.parse(end.text),
          path = widget.path;
      final entries =
          widget.report.positions
              .map((p) => p.entry)
              .where((e) => selected.contains(e.key))
              .toList();
      final step = hours, ayanamsa = widget.natal.settings.ayanamsa;
      final r = await Isolate.run(
        () => scanCatalogGraph(
          a,
          b,
          entries,
          (t) => calculateCatalog(t, path, entries, ayanamsa: ayanamsa),
          hours: step,
        ),
      );
      if (mounted)
        setState(() {
          result = r;
          plotted = entries;
        });
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    return ExpansionTile(
      title: const Text('Asteroid ve yıldız grafik efemerisi'),
      children: [
        TextField(
          controller: start,
          onChanged: (_) => setState(clearScan),
          enabled: !busy,
          decoration: const InputDecoration(
            labelText: 'Başlangıç UTC (ISO 8601)',
          ),
        ),
        TextField(
          controller: end,
          onChanged: (_) => setState(clearScan),
          enabled: !busy,
          decoration: const InputDecoration(
            labelText: 'Bitiş UTC (en fazla 366 gün)',
          ),
        ),
        SizedBox(
          height: 200,
          child: ListView(
            children: [
              for (final p in widget.report.positions)
                CheckboxListTile(
                  title: Text(p.entry.name),
                  subtitle: Text(p.entry.key),
                  value: selected.contains(p.entry.key),
                  onChanged:
                      busy
                          ? null
                          : (v) => setState(() {
                            if (v == true) {
                              clearScan();
                              selected.add(p.entry.key);
                            } else {
                              clearScan();
                              selected.remove(p.entry.key);
                            }
                          }),
                ),
            ],
          ),
        ),
        Text('${selected.length} seçili (en fazla 20)'),
        DropdownButton<int>(
          value: hours,
          items: [
            for (final h in [6, 12, 24])
              DropdownMenuItem(value: h, child: Text('$h saat örnekleme')),
          ],
          onChanged:
              busy
                  ? null
                  : (v) => setState(() {
                    clearScan();
                    hours = v!;
                  }),
        ),
        DropdownButton<num>(
          value: dial,
          items: [
            for (final d in graphDials)
              DropdownMenuItem(value: d, child: Text('$d° kadran')),
          ],
          onChanged: (v) => setState(() => dial = v!),
        ),
        SwitchListTile(
          title: const Text('Natal gezegen referansları'),
          value: refs,
          onChanged: (v) => setState(() => refs = v),
        ),
        SwitchListTile(
          title: const Text('Natal asteroid ve yıldız referansları'),
          value: extraRefs,
          onChanged: (v) => setState(() => extraRefs = v),
        ),
        FilledButton(
          onPressed: busy ? null : run,
          child: Text(busy ? 'Hesaplanıyor…' : 'Grafik oluştur'),
        ),
        Text(error),
        if (r != null) ...[
          Text('${r.samples.length} örnek • UTC'),
          SizedBox(
            height: 320,
            child: InteractiveViewer(
              maxScale: 8,
              child: CustomPaint(
                painter: GraphPainter(
                  r.samples,
                  plotted.map((e) => e.key).toList(),
                  dial,
                  [
                    if (refs) ...widget.natal.planets,
                    if (extraRefs)
                      for (final p in widget.report.positions)
                        Planet(p.entry.name, p.longitude, p.speed),
                  ],
                ),
              ),
            ),
          ),
          for (var i = 0; i < plotted.length; i++)
            Text(
              '● ${plotted[i].name} • ${plotted[i].key}${plotted[i].number != null ? ' • Retro örnek: ${r.retroSamples[plotted[i].key] ?? 0}' : ''}',
              style: TextStyle(color: graphColors[i % graphColors.length]),
            ),
          for (final e in r.errors.values) SelectableText(e),
          const Text(
            'Eksik örnekler birleştirilmez. Kesişimler görsel referanstır; kesin açı zamanı değildir. Retro örnek sayısı dönem süresi değildir.',
          ),
        ],
      ],
    );
  }
}
