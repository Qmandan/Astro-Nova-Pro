import 'reports.dart';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'dynamic_report.dart';

class DynamicPanel extends StatefulWidget {
  final ChartData natal;
  final double lat, lon;
  final String system;
  final Map<int, double> orbs;
  const DynamicPanel({
    super.key,
    required this.natal,
    required this.lat,
    required this.lon,
    required this.system,
    required this.orbs,
  });
  @override
  State<DynamicPanel> createState() => _DynamicPanelState();
}

class _DynamicPanelState extends State<DynamicPanel> {
  final start = TextEditingController(
    text: DateTime.now().toUtc().toIso8601String(),
  );
  final end = TextEditingController(
    text:
        DateTime.now().toUtc().add(const Duration(days: 30)).toIso8601String(),
  );
  late final Set<String> selected =
      widget.natal.planets.map((p) => p.name).toSet();
  String? interval;
  List<DynamicEvent> events = [];
  bool busy = false;
  String message = '';
  void clearScan() {
    interval = null;
    events = [];
    message = '';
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
      interval = null;
      events = [];
      message = '';
    });
    try {
      final a = DateTime.parse(start.text), b = DateTime.parse(end.text);
      final natal = widget.natal,
          lat = widget.lat,
          lon = widget.lon,
          system = widget.system,
          orbs = Map<int, double>.of(widget.orbs),
          names = Set<String>.of(selected);
      final result = await _runDynamicWorker(
        a,
        b,
        natal,
        lat,
        lon,
        system,
        orbs,
        names,
      );
      if (mounted)
        setState(() {
          interval = 'UTC $a – $b • ${names.join(", ")}';
          events = result;
          message = '${result.length} olay • UTC';
        });
    } catch (e) {
      if (mounted) setState(() => message = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('Dinamik rapor / transit takvimi'),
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
      Wrap(
        children: [
          for (final p in widget.natal.planets)
            FilterChip(
              label: Text(p.name),
              selected: selected.contains(p.name),
              onSelected:
                  busy
                      ? null
                      : (v) => setState(() {
                        if (v) {
                          clearScan();
                          selected.add(p.name);
                        } else {
                          clearScan();
                          selected.remove(p.name);
                        }
                      }),
            ),
        ],
      ),
      FilledButton(
        onPressed: busy ? null : run,
        child: Text(busy ? 'Hesaplanıyor…' : 'Rapor oluştur'),
      ),
      Text(message),
      if (interval != null)
        ReportButton(
          'Transit takvimi',
          () => [
            interval!,
            '3 saatlik tarama • kısa temaslar kaçabilir',
            for (final e in events) '${e.utc} ${e.label}',
          ].join('\n'),
        ),
      if (events.isNotEmpty)
        SizedBox(
          height: 420,
          child: ListView.builder(
            itemCount: events.length,
            itemBuilder:
                (context, i) => ListTile(
                  title: Text(events[i].label),
                  subtitle: Text(events[i].utc.toIso8601String()),
                ),
          ),
        ),
      const Text(
        '3 saatlik tarama; çok kısa veya teğet olaylar kaçabilir. Ev sınırları natal haritaya aittir.',
      ),
    ],
  );
}

Future<List<DynamicEvent>> _runDynamicWorker(
  DateTime a,
  DateTime b,
  ChartData natal,
  double lat,
  double lon,
  String system,
  Map<int, double> orbs,
  Set<String> names,
) => Isolate.run(() {
  final ep = Ephemeris();
  return DynamicReport(
    (t) => natal.settings.calculate(ep, t, lat, lon, system),
  ).scan(a, b, natal, orbs, names);
});
