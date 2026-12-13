import 'reports.dart';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'graph_ephemeris.dart';
import 'midpoints.dart';
import 'dynamic_report.dart';

class GraphPanel extends StatefulWidget {
  final ChartData natal;
  final double lat, lon;
  final String system;
  final Map<int, double> orbs;
  const GraphPanel({
    super.key,
    required this.natal,
    required this.lat,
    required this.lon,
    required this.system,
    required this.orbs,
  });
  @override
  State<GraphPanel> createState() => _GraphPanelState();
}

class _GraphPanelState extends State<GraphPanel> {
  final start = TextEditingController(
    text: DateTime.now().toUtc().toIso8601String(),
  );
  final end = TextEditingController(
    text:
        DateTime.now().toUtc().add(const Duration(days: 30)).toIso8601String(),
  );
  late final Set<String> names =
      widget.natal.planets.map((p) => p.name).toSet();
  num dial = 90;
  bool busy = false,
      reference = true,
      midpointReference = false,
      movingMidpoints = false;
  String message = '';
  List<GraphSample> samples = [];
  List<TimeSpan> spans = [];
  List<DynamicEvent> hits = [];
  List<String> plotted = [];
  void clearScan() {
    samples = [];
    hits = [];
    spans = [];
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
      message = '';
      samples = [];
      spans = [];
      hits = [];
      plotted = [];
    });
    try {
      final a = DateTime.parse(start.text),
          b = DateTime.parse(end.text),
          selected = Set<String>.of(names);
      final natal = widget.natal,
          lat = widget.lat,
          lon = widget.lon,
          system = widget.system,
          orbs = Map<int, double>.of(widget.orbs);
      final result = await _runGraphWorker(
        a,
        b,
        natal,
        lat,
        lon,
        system,
        orbs,
        selected,
      );
      if (mounted)
        setState(() {
          samples = result.$1;
          spans = result.$2;
          hits = result.$3;
          plotted = selected.toList();
          message =
              '${samples.length} örnek • ${spans.length} gözlenen orb aralığı • UTC';
        });
    } catch (e) {
      if (mounted) setState(() => message = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  List<Planet> get references => [
    if (reference) ...widget.natal.planets,
    if (midpointReference)
      for (final m in midpoints(
        widget.natal.planets.where((p) => plotted.contains(p.name)).toList(),
      )) ...[
        Planet('${m.a.name}/${m.b.name}', m.longitude, 0),
        if (180 % dial != 0)
          Planet('${m.a.name}/${m.b.name} karşı', m.opposite, 0),
      ],
  ];
  @override
  Widget build(BuildContext context) {
    final graphSamples =
        movingMidpoints ? continuousAxes(samples, dial) : samples;
    final graphNames =
        graphSamples.isEmpty
            ? plotted
            : graphSamples.first.positions.keys.toList();
    return ExpansionTile(
      title: const Text('Grafik efemeris / Time Maps'),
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
                selected: names.contains(p.name),
                onSelected:
                    busy
                        ? null
                        : (v) => setState(() {
                          if (v) {
                            clearScan();
                            names.add(p.name);
                          } else {
                            clearScan();
                            names.remove(p.name);
                          }
                        }),
              ),
          ],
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
          title: const Text('Natal referans çizgileri'),
          value: reference,
          onChanged: (v) => setState(() => reference = v),
        ),
        SwitchListTile(
          title: const Text('Natal orta nokta referansları'),
          subtitle: const Text(
            'Seçili gezegen çiftleri; yalnızca grafik çizgileri',
          ),
          value: midpointReference,
          onChanged: (v) => setState(() => midpointReference = v),
        ),
        SwitchListTile(
          title: const Text('Transit orta nokta çizgileri'),
          subtitle: const Text(
            '6 saatlik örnekler; kesin temas raporuna dahil değildir',
          ),
          value: movingMidpoints,
          onChanged: (v) => setState(() => movingMidpoints = v),
        ),
        FilledButton(
          onPressed: busy ? null : run,
          child: Text(
            busy ? 'Hesaplanıyor…' : 'Grafik ve zaman raporu oluştur',
          ),
        ),
        Text(message),
        if (samples.isNotEmpty) ...[
          ReportButton(
            'Time Maps • $dial°',
            () => [
              'UTC ${samples.first.utc} – ${samples.last.utc} • ${plotted.join(", ")}',
              'Tarama 3 saat, grafik 6 saat • örnekler arasında olay kaçabilir',
              for (final h in hits) '${h.label} ${h.utc}',
              for (final s in spans)
                '${s.label} ${s.clippedStart ? "≤" : ""}${s.start} – ${s.clippedEnd ? "≥" : ""}${s.end}',
            ].join('\n'),
          ),
          SizedBox(
            height: 320,
            child: InteractiveViewer(
              maxScale: 8,
              child: CustomPaint(
                painter: GraphPainter(
                  graphSamples,
                  graphNames,
                  dial,
                  references,
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            children: [
              for (var i = 0; i < graphNames.length; i++)
                Text(
                  '● ${graphNames[i]}',
                  style: TextStyle(color: graphColors[i % graphColors.length]),
                ),
            ],
          ),
          const Text('Kesin açılar (UTC)'),
          SizedBox(
            height: 180,
            child: ListView.builder(
              itemCount: hits.length,
              itemBuilder:
                  (c, i) => ListTile(
                    title: Text(hits[i].label),
                    subtitle: Text(hits[i].utc.toIso8601String()),
                  ),
            ),
          ),
          const Text('Time Maps • gözlenen orb aralıkları'),
          SizedBox(
            height: 360,
            child: ListView.builder(
              itemCount: spans.length,
              itemBuilder: (c, i) {
                final s = spans[i];
                final total =
                    samples.last.utc
                        .difference(samples.first.utc)
                        .inMicroseconds;
                final left =
                    s.start.difference(samples.first.utc).inMicroseconds /
                    total;
                final width = s.end.difference(s.start).inMicroseconds / total;
                return Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.label),
                      Text(
                        '${s.clippedStart ? '≤ ' : ''}${s.start.toIso8601String()} – ${s.clippedEnd ? '≥ ' : ''}${s.end.toIso8601String()}',
                        style: const TextStyle(fontSize: 10),
                      ),
                      LayoutBuilder(
                        builder:
                            (c, k) => Stack(
                              children: [
                                Container(height: 12, color: Colors.white12),
                                Positioned(
                                  left: k.maxWidth * left,
                                  width: k.maxWidth * width,
                                  height: 12,
                                  child: Container(color: Colors.tealAccent),
                                ),
                              ],
                            ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Text(
            'Başlangıçta orb içinde olan etkiler dahil edilir. 6 saatlik grafik örnekleri; olay taraması 3 saat. Örnekler arasında kaçan temaslar olabilir.',
          ),
        ],
      ],
    );
  }
}

const graphColors = [
  Colors.amber,
  Colors.white,
  Colors.cyan,
  Colors.pinkAccent,
  Colors.redAccent,
  Colors.orange,
  Colors.lightGreen,
  Colors.blueAccent,
  Colors.tealAccent,
  Colors.purpleAccent,
  Colors.grey,
];

class GraphPainter extends CustomPainter {
  final List<GraphSample> samples;
  final List<String> names;
  final num dial;
  final List<Planet> natal;
  GraphPainter(this.samples, this.names, this.dial, this.natal);
  @override
  void paint(Canvas c, Size s) {
    if (s.width < 70 || s.height < 60) return;
    final w = s.width - 58, h = s.height - 44;
    final total = samples.last.utc.difference(samples.first.utc).inMicroseconds;
    double x(DateTime t) =>
        40 + w * t.difference(samples.first.utc).inMicroseconds / total;
    double y(double d) => 12 + h * (1 - d / dial);
    void label(String v, Offset p) {
      final t = TextPainter(
        text: TextSpan(
          text: v,
          style: const TextStyle(color: Colors.white70, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, p);
    }

    for (var i = 0; i <= 6; i++) {
      final d = dial * i / 6;
      c.drawLine(
        Offset(40, y(d)),
        Offset(40 + w, y(d)),
        Paint()..color = Colors.white24,
      );
      label('${d % 1 == 0 ? d.toInt() : d}°', Offset(0, y(d) - 5));
    }
    for (var i = 0; i <= 3; i++) {
      final t = samples.first.utc.add(Duration(microseconds: total * i ~/ 3));
      c.drawLine(
        Offset(x(t), 12),
        Offset(x(t), 12 + h),
        Paint()..color = Colors.white12,
      );
      label('${t.day}/${t.month}', Offset(x(t) - 10, 16 + h));
    }
    for (final p in natal) {
      final yy = y(foldLongitude(p.longitude, dial));
      final pen = Paint()..color = Colors.white38;
      if (p.name.contains('/')) {
        for (double xx = 40; xx < 40 + w; xx += 8) {
          c.drawLine(
            Offset(xx, yy),
            Offset(xx + 4 > 40 + w ? 40 + w : xx + 4, yy),
            pen,
          );
        }
      } else {
        c.drawLine(Offset(40, yy), Offset(40 + w, yy), pen);
      }
    }
    for (var n = 0; n < names.length; n++) {
      final p =
          Paint()
            ..color = graphColors[n % graphColors.length]
            ..strokeWidth = names[n].contains('/') ? 0.8 : 1.5;
      for (var i = 1; i < samples.length; i++) {
        final a = samples[i - 1], b = samples[i];
        final u = a.positions[names[n]], v = b.positions[names[n]];
        if (u == null || v == null) continue;
        final xa = x(a.utc), dx = x(b.utc) - xa;
        final midpoint = names[n].contains('/');
        final adjusted =
            midpoint &&
                    dial != 360 &&
                    180 % dial == 0 &&
                    dialDistance(u, v, 360) > 90
                ? normalize(v + 180, 360)
                : v;
        if (dialDistance(u, adjusted, 360) >= dial ||
            (midpoint && dialDistance(u, adjusted, 360) > 90))
          continue;
        for (final seg in dialSegments(u, adjusted, dial)) {
          c.drawLine(
            Offset(xa + dx * seg[0], y(seg[1])),
            Offset(xa + dx * seg[2], y(seg[3])),
            p,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant GraphPainter old) => true;
}

Future<(List<GraphSample>, List<TimeSpan>, List<DynamicEvent>)> _runGraphWorker(
  DateTime a,
  DateTime b,
  ChartData natal,
  double lat,
  double lon,
  String system,
  Map<int, double> orbs,
  Set<String> selected,
) => Isolate.run(() {
  final ep = Ephemeris();
  ChartData at(DateTime t) => natal.settings.calculate(ep, t, lat, lon, system);
  final points = GraphEphemeris(at).scan(a, b, selected);
  final events = DynamicReport(at).scan(a, b, natal, orbs, selected);
  final initial = <String>{};
  for (final p in points.first.positions.entries) {
    for (final n in natal.planets) {
      for (final entry in orbs.entries) {
        final angle = entry.key, orb = entry.value;
        if (!orb.isFinite || orb <= 0 || orb > 15 || angle < 0 || angle > 180)
          continue;
        if ([
          n.longitude + angle,
          n.longitude - angle,
        ].any((target) => signedAngle(p.value - target).abs() <= orb)) {
          initial.add('${p.key} – natal ${n.name} $angle°');
        }
      }
    }
  }
  return (
    points,
    timeSpans(events, a, b, initiallyActive: initial),
    events.where((e) => e.label.endsWith(': kesin açı')).toList(),
  );
});
