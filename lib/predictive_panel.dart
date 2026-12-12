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
  String mode = 'progress', message = '';
  ChartData? result;
  @override
  void dispose() {
    date.dispose();
    super.dispose();
  }

  void run() {
    setState(() {
      result = null;
      message = '';
      try {
        final t = DateTime.parse(date.text);
        if (!t.isUtc)
          throw FormatException('UTC için Z veya saat farkı girin.');
        final p = Predictive(
          Ephemeris(),
          widget.lat,
          widget.lon,
          widget.system,
          settings: widget.natal.settings,
        );
        if (mode == 'progress') {
          result = p.progressed(widget.birth, t);
          message = 'Sembolik tarih: ${p.progressedTime(widget.birth, t)}';
        } else if (mode == 'arc') {
          result = p.solarArc(widget.birth, t);
          message = 'Direkt Güneş yayı; natal evler de aynı yayla ilerletilir.';
        } else {
          final r = p.nextReturn(widget.birth, t, mode == 'solar' ? 0 : 1);
          result = p.at(r);
          message = 'Dönüş UTC: ${r.toIso8601String()}';
        }
      } catch (e) {
        message = e.toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('İleri öngörü teknikleri'),
    children: [
      DropdownButton<String>(
        value: mode,
        items: const [
          DropdownMenuItem(
            value: 'progress',
            child: Text('Sekonder progresyon'),
          ),
          DropdownMenuItem(value: 'arc', child: Text('Solar Arc')),
          DropdownMenuItem(value: 'solar', child: Text('Sonraki Solar Return')),
          DropdownMenuItem(value: 'lunar', child: Text('Sonraki Lunar Return')),
        ],
        onChanged:
            (v) => setState(() {
              mode = v!;
              result = null;
              message = '';
            }),
      ),
      TextField(
        controller: date,
        decoration: const InputDecoration(
          labelText: 'Hedef / arama başlangıcı UTC',
        ),
        onChanged: (_) => setState(() => result = null),
      ),
      FilledButton(onPressed: run, child: const Text('Hesapla')),
      Text(message),
      if (result != null) ...[
        ReportButton(
          'Öngörüm • $mode',
          () =>
              '${DateTime.parse(date.text).toUtc()} • $message\n${chartText(result!)}',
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
