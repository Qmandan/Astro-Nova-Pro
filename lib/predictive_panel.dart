import 'dart:isolate';
import 'reports.dart';
import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'analysis.dart';
import 'pro_analysis.dart';
import 'predictive.dart';

class PredictivePanel extends StatefulWidget {
  final DateTime birth;
  final ChartData natal;
  final double lat, lon;
  final String system;
  final Map<int, double> orbs;
  const PredictivePanel({
    super.key,
    required this.birth,
    required this.natal,
    required this.lat,
    required this.lon,
    required this.system,
    required this.orbs,
  });
  @override
  State<PredictivePanel> createState() => _PredictivePanelState();
}

class _PredictivePanelState extends State<PredictivePanel> {
  final date = TextEditingController(
    text: DateTime.now().toUtc().toIso8601String(),
  );
  String mode = 'solar', message = '';
  ChartData? result;
  @override
  void dispose() {
    date.dispose();
    super.dispose();
  }

  int revision = 0;
  void clear() {
    revision++;
    result = null;
    message = '';
  }

  Future<void> run() async {
    setState(clear);
    final ticket = revision;
    try {
      final target = DateTime.parse(date.text);
      if (!target.isUtc)
        throw const FormatException('UTC için Z veya saat farkı girin.');
      setState(() => message = 'Hesaplanıyor…');
      final output = await forecast(
        widget.birth,
        target,
        widget.lat,
        widget.lon,
        widget.system,
        widget.natal.settings,
        mode,
      );
      if (mounted && ticket == revision)
        setState(() {
          result = output.$1;
          message = output.$2;
        });
    } catch (e) {
      if (mounted && ticket == revision) setState(() => message = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('İleri öngörü teknikleri'),
    children: [
      DropdownButton<String>(
        isExpanded: true,
        value: mode,
        items: const [
          DropdownMenuItem(value: 'solar', child: Text('Sonraki Solar Return')),
          DropdownMenuItem(value: 'lunar', child: Text('Sonraki Lunar Return')),
          DropdownMenuItem(
            value: 'progress',
            child: Text('Sekonder progresyon'),
          ),
          DropdownMenuItem(value: 'arc', child: Text('Solar Arc')),
        ],
        onChanged:
            (v) => setState(() {
              mode = v!;
              clear();
              result = null;
              message = '';
            }),
      ),
      TextField(
        controller: date,
        decoration: const InputDecoration(
          labelText: 'Hedef / arama başlangıcı UTC',
        ),
        onChanged: (_) => setState(clear),
      ),
      FilledButton(onPressed: run, child: const Text('Hesapla')),
      Text(message),
      if (result != null) ...[
        ReportButton(
          'Öngörüm • $mode',
          () =>
              '${DateTime.parse(date.text).toUtc()} • $message\n${chartText(result!)}\n${[for (final a in crossAspects(widget.natal.planets, result!.planets, widget.orbs)) '${a.a.name} / ${a.b.name} ${a.angle}° Δ${a.orb}°'].join('\n')}',
        ),
        Text('ASC ${degree(result!.asc)} • MC ${degree(result!.mc)}'),
        for (final x in result!.planets)
          ListTile(title: Text(x.name), subtitle: Text(degree(x.longitude))),
        for (final x in crossAspects(
          widget.natal.planets,
          result!.planets,
          widget.orbs,
        ))
          ListTile(
            title: Text('${x.a.name} / ${x.b.name}'),
            subtitle: Text('${x.angle}°'),
            trailing: Text(x.orb.toStringAsFixed(2)),
          ),
      ],
    ],
  );
}

Future<(ChartData, String)> forecast(
  DateTime birth,
  DateTime t,
  double lat,
  double lon,
  String system,
  EngineSettings settings,
  String mode,
) => Isolate.run(() {
  final p = Predictive(Ephemeris(), lat, lon, system, settings: settings);
  if (mode == 'progress')
    return (
      p.progressed(birth, t),
      'Sembolik tarih: ${p.progressedTime(birth, t)}',
    );
  if (mode == 'arc')
    return (
      p.solarArc(birth, t),
      'Direkt Güneş yayı; natal evler de aynı yayla ilerletilir.',
    );
  final r = p.nextReturn(birth, t, mode == 'solar' ? 0 : 1);
  return (p.at(r), 'Dönüş UTC: ${r.toIso8601String()}');
});
