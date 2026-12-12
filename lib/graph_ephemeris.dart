import 'ephemeris.dart';
import 'analysis.dart';
import 'midpoints.dart';
import 'dynamic_report.dart';

class GraphSample {
  final DateTime utc;
  final Map<String, double> positions;
  GraphSample(this.utc, this.positions);
}

class GraphEphemeris {
  final ChartData Function(DateTime) sample;
  GraphEphemeris(this.sample);
  List<GraphSample> scan(DateTime start, DateTime end, Set<String> names) {
    if (!start.isUtc ||
        !end.isUtc ||
        !end.isAfter(start) ||
        end.difference(start) > const Duration(days: 366))
      throw ArgumentError('UTC aralığı en fazla 366 gün olmalı.');
    if (names.isEmpty) throw ArgumentError('Gezegen seçin.');
    final out = <GraphSample>[];
    var t = start;
    while (true) {
      final chart = sample(t);
      out.add(
        GraphSample(t, {
          for (final p in chart.planets)
            if (names.contains(p.name)) p.name: norm(p.longitude),
        }),
      );
      if (t == end) break;
      final next = t.add(const Duration(hours: 6));
      t = next.isAfter(end) ? end : next;
    }
    return out;
  }
}

double foldLongitude(double longitude, num dial) => norm(longitude) % dial;
// Split a line at the dial seam, interpolating the crossing fraction.
List<List<double>> dialSegments(double a, double b, num dial) {
  final y = foldLongitude(a, dial), delta = signedAngle(b - a), z = y + delta;
  if (delta.abs() >= dial)
    throw ArgumentError('Örnekleme aralığı kadran için fazla büyük.');
  if (z >= dial) {
    final f = (dial - y) / delta;
    return [
      [0, y, f, dial.toDouble()],
      [f, 0, 1, z - dial],
    ];
  }
  if (z < 0) {
    final f = -y / delta;
    return [
      [0, y, f, 0],
      [f, dial.toDouble(), 1, z + dial],
    ];
  }
  return [
    [0, y, 1, z],
  ];
}

class TimeSpan {
  final String label;
  final DateTime start, end;
  final bool clippedStart, clippedEnd;
  TimeSpan(
    this.label,
    this.start,
    this.end,
    this.clippedStart,
    this.clippedEnd,
  );
}

// Pair observed ingress/egress; do not invent an interval for an exact hit.
List<TimeSpan> timeSpans(
  List<DynamicEvent> events,
  DateTime start,
  DateTime end, {
  Set<String> initiallyActive = const {},
}) {
  final active = <String, DateTime>{
    for (final key in initiallyActive) key: start,
  };
  final seen = <String>{...initiallyActive};
  final out = <TimeSpan>[];
  final sorted = [...events]..sort((a, b) => a.utc.compareTo(b.utc));
  for (final e in sorted) {
    if (e.utc.isBefore(start) || e.utc.isAfter(end)) continue;
    final ingress = e.label.endsWith(': orb girişi'),
        egress = e.label.endsWith(': orb çıkışı');
    if (!ingress && !egress) continue;
    final key = e.label.substring(0, e.label.lastIndexOf(':'));
    if (ingress) {
      active.putIfAbsent(key, () => e.utc);
    } else {
      final a = active.remove(key);
      if (a != null || !seen.contains(key))
        out.add(
          TimeSpan(
            key,
            a ?? start,
            e.utc,
            a == null || (initiallyActive.contains(key) && a == start),
            false,
          ),
        );
    }
    seen.add(key);
  }
  for (final e in active.entries) {
    out.add(
      TimeSpan(
        e.key,
        e.value,
        end,
        initiallyActive.contains(e.key) && e.value == start,
        true,
      ),
    );
  }
  out.sort((a, b) => a.start.compareTo(b.start));
  return out;
}

const graphDials = <num>[11.25, 22.5, 30, 45, 60, 90, 180, 360];
// The short-arc midpoint changes branch at opposition. Follow the axis
// closest to the previous sample without changing the underlying chart.
List<GraphSample> continuousAxes(List<GraphSample> samples, num dial) {
  final out = <GraphSample>[];
  for (final s in samples) {
    final values = {...s.positions};
    for (final m in midpoints([
      for (final e in s.positions.entries) Planet(e.key, e.value, 0),
    ])) {
      final key = '${m.a.name}/${m.b.name}';
      final last = out.lastOrNull?.positions[key];
      final flip = last != null && signedAngle(last - m.longitude).abs() > 90;
      values[key] = flip ? m.opposite : m.longitude;
      if (180 % dial != 0)
        values['$key karşı'] = flip ? m.longitude : m.opposite;
    }
    out.add(GraphSample(s.utc, values));
  }
  return out;
}
