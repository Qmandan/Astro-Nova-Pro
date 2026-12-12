import 'reports.dart';
import 'chart_studio.dart';
import 'chart_session.dart';
import 'chart_layers.dart';
import 'package:flutter/material.dart';
import 'ephemeris.dart';
import 'analysis.dart';
import 'pro_analysis.dart';
import 'relationship.dart';

class RelationshipPanel extends StatefulWidget {
  final String profile;
  final ChartData natal;
  final DateTime birth;
  final double lat, lon;
  final String system;
  final Map<int, double> orbs;
  const RelationshipPanel({
    super.key,
    this.profile = '',
    required this.natal,
    required this.birth,
    required this.lat,
    required this.lon,
    required this.system,
    required this.orbs,
  });
  @override
  State<RelationshipPanel> createState() => _RelationshipPanelState();
}

class _RelationshipPanelState extends State<RelationshipPanel> {
  final date = TextEditingController(),
      lat = TextEditingController(),
      lon = TextEditingController(),
      number = TextEditingController(text: '9');
  String mode = 'syn', error = '';
  List<Planet>? points;
  ChartData? chart;
  bool comparison = false;
  @override
  void dispose() {
    for (final c in [date, lat, lon, number]) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime? epoch;
  void run() {
    setState(() {
      points = null;
      chart = null;
      error = '';
      comparison = false;
      try {
        final a = widget.natal;
        if (mode == 'drac') {
          chart = draconic(a);
        } else if (mode == 'harm') {
          points = harmonic(a, int.parse(number.text));
        } else {
          final t = DateTime.parse(date.text);
          if (!t.isUtc)
            throw FormatException('UTC saatini Z veya saat farkıyla girin.');
          final x = double.parse(lat.text), y = double.parse(lon.text);
          if (!x.isFinite || !y.isFinite || x.abs() >= 90 || y.abs() > 180)
            throw FormatException('Koordinat geçersiz.');
          epoch = t;
          final e = Ephemeris();
          if (mode == 'dav') {
            final g = geographicMidpoint(widget.lat, widget.lon, x, y);
            final dt = davisonTime(widget.birth, t);
            epoch = dt;
            chart = a.settings.calculate(e, dt, g[0], g[1], widget.system);
            error =
                'UTC: $dt • ${g[0].toStringAsFixed(4)}, ${g[1].toStringAsFixed(4)}';
          } else {
            final b = a.settings.calculate(e, t, x, y, widget.system);
            if (mode == 'comp') {
              chart = composite(a, b);
            } else {
              chart = b;
              comparison = true;
            }
          }
        }
        points ??= chart!.planets;
      } catch (e) {
        error = e.toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) => ExpansionTile(
    title: const Text('İlişki ve özel haritalar'),
    children: [
      DropdownButton<String>(
        value: mode,
        items: const [
          DropdownMenuItem(value: 'syn', child: Text('Sinastri')),
          DropdownMenuItem(value: 'comp', child: Text('Kompozit')),
          DropdownMenuItem(value: 'dav', child: Text('Davison')),
          DropdownMenuItem(value: 'drac', child: Text('Drakonik')),
          DropdownMenuItem(value: 'harm', child: Text('Harmonik')),
        ],
        onChanged:
            (v) => setState(() {
              mode = v!;
              points = null;
              chart = null;
              error = '';
            }),
      ),
      if (mode == 'harm')
        TextField(
          onChanged:
              (_) => setState(() {
                points = null;
                chart = null;
                error = '';
              }),
          controller: number,
          decoration: const InputDecoration(labelText: 'Harmonik (1–360)'),
        ),
      if (['syn', 'comp', 'dav'].contains(mode)) ...[
        TextField(
          onChanged:
              (_) => setState(() {
                points = null;
                chart = null;
                error = '';
              }),
          controller: date,
          decoration: const InputDecoration(
            labelText: 'İkinci kişi UTC (ISO 8601)',
          ),
        ),
        TextField(
          onChanged:
              (_) => setState(() {
                points = null;
                chart = null;
                error = '';
              }),
          controller: lat,
          decoration: const InputDecoration(labelText: 'Enlem'),
        ),
        TextField(
          onChanged:
              (_) => setState(() {
                points = null;
                chart = null;
                error = '';
              }),
          controller: lon,
          decoration: const InputDecoration(labelText: 'Boylam'),
        ),
      ],
      FilledButton(onPressed: run, child: const Text('Hesapla')),
      Text(error),
      if (chart != null && ['syn', 'dav', 'comp'].contains(mode))
        OutlinedButton(
          onPressed: () {
            final kind =
                {
                  'syn': Kind.relationship,
                  'dav': Kind.davison,
                  'comp': Kind.composite,
                }[mode]!;
            final layer = ChartLayer.fromChart(
              id: kind.name,
              label:
                  {
                    'syn': 'İkinci natal',
                    'dav': 'Davison',
                    'comp': 'Kompozit',
                  }[mode]!,
              kind: kind,
              utc: epoch!,
              chart: chart!,
            );
            final r = ChartRequest(
              widget.natal,
              widget.birth,
              widget.lat,
              widget.lon,
              widget.system,
              '${widget.profile} • İlişki',
              widget.orbs,
              partner: layer,
            );
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChartStudio(r)),
            );
          },
          child: const Text('İlişki katmanları'),
        ),
      if (chart != null)
        Text('ASC ${degree(chart!.asc)} • MC ${degree(chart!.mc)}'),
      if (points != null) ...[
        ReportButton(
          'İlişki • $mode',
          () =>
              '${mode == "harm"
                  ? number.text
                  : mode == "drac"
                  ? widget.birth
                  : DateTime.parse(date.text).toUtc()} $error\n${chart == null ? positions(points!) : chartText(chart!)}\n${[if (comparison)
                for (final a in crossAspects(widget.natal.planets, points!, widget.orbs)) '${a.a.name} / ${a.b.name} ${a.angle}° Δ${a.orb}°'].join('\n')}',
        ),
        for (final p in points!)
          ListTile(title: Text(p.name), trailing: Text(degree(p.longitude))),
        if (comparison)
          for (final a in crossAspects(
            widget.natal.planets,
            points!,
            widget.orbs,
          ))
            ListTile(
              title: Text('${a.a.name} / ${a.b.name}'),
              subtitle: Text('${a.angle}°'),
              trailing: Text(a.orb.toStringAsFixed(2)),
            ),
      ],
    ],
  );
}
