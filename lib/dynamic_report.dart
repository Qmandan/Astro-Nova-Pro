import 'ephemeris.dart';
import 'analysis.dart';

class DynamicEvent {
  final DateTime utc;
  final String label;
  DynamicEvent(this.utc, this.label);
}

// Continuous signed angular distance, in degrees.
double signedAngle(double x) => norm(x + 180) - 180;

class DynamicReport {
  final ChartData Function(DateTime) sample;
  DynamicReport(this.sample);
  List<DynamicEvent> scan(
    DateTime start,
    DateTime end,
    ChartData natal,
    Map<int, double> orbs,
    Set<String> selected,
  ) {
    if (!start.isUtc ||
        !end.isUtc ||
        !end.isAfter(start) ||
        end.difference(start) > const Duration(days: 366))
      throw ArgumentError('UTC tarih aralığı 1–366 gün olmalı.');
    final events = <DynamicEvent>[];
    final cache = <int, ChartData>{};
    ChartData at(DateTime t) =>
        cache.putIfAbsent(t.millisecondsSinceEpoch, () => sample(t));
    void crossing(
      DateTime a,
      DateTime b,
      double Function(DateTime) fn,
      String label,
    ) {
      var fa = fn(a);
      final fb = fn(b);
      if (!fa.isFinite || !fb.isFinite || (fa - fb).abs() > 180) return;
      if (fa == 0) {
        if (a == start && fb != 0) events.add(DynamicEvent(a, label));
        return;
      }
      if ((fa > 0) == (fb > 0) && fb != 0) return;
      while (b.difference(a).inMilliseconds > 1000) {
        final m = a.add(
          Duration(milliseconds: b.difference(a).inMilliseconds ~/ 2),
        );
        final fm = fn(m);
        if (fm == 0) {
          b = m;
          break;
        }
        if ((fm > 0) == (fa > 0)) {
          a = m;
          fa = fm;
        } else {
          b = m;
        }
      }
      events.add(DynamicEvent(b, label));
    }

    var a = start;
    while (a.isBefore(end)) {
      final next = a.add(const Duration(hours: 3));
      final b = next.isAfter(end) ? end : next;
      final ca = at(a), cb = at(b);
      for (var i = 0; i < ca.planets.length; i++) {
        final p = ca.planets[i];
        if (!selected.contains(p.name)) continue;
        double lon(DateTime t) => at(t).planets[i].longitude;
        double speed(DateTime t) => at(t).planets[i].speed;
        final nextSpeed = cb.planets[i].speed;
        // A station exactly on a sample belongs to the preceding interval.
        if (p.speed != 0 && nextSpeed == 0) {
          events.add(
            DynamicEvent(
              b,
              '${p.name}: ${p.speed > 0 ? "Retro başlangıcı" : "Direkt hareket"}',
            ),
          );
        } else if (nextSpeed != 0 &&
            (p.speed * nextSpeed < 0 || (a == start && p.speed == 0))) {
          crossing(
            a,
            b,
            speed,
            '${p.name}: ${nextSpeed < 0 ? "Retro başlangıcı" : "Direkt hareket"}',
          );
        }
        // Split angular searches at a detected station, preserving both crossings.
        final cuts = <DateTime>[a];
        if (p.speed * nextSpeed < 0) {
          var lo = a, hi = b;
          final negative = speed(a) < 0;
          while (hi.difference(lo).inMilliseconds > 1000) {
            final mid = lo.add(
              Duration(milliseconds: hi.difference(lo).inMilliseconds ~/ 2),
            );
            if ((speed(mid) < 0) == negative) {
              lo = mid;
            } else {
              hi = mid;
            }
          }
          if (hi.isAfter(a) && hi.isBefore(b)) cuts.add(hi);
        }
        cuts.add(b);
        for (var segment = 0; segment < cuts.length - 1; segment++) {
          final a = cuts[segment], b = cuts[segment + 1];
          for (var k = 0; k < 12; k++) {
            final boundary = k * 30.0;
            crossing(
              a,
              b,
              (t) => signedAngle(lon(t) - boundary),
              '${p.name}: burç sınırı ${k * 30}°',
            );
            if (k < natal.houses.length)
              crossing(
                a,
                b,
                (t) => signedAngle(lon(t) - natal.houses[k]),
                '${p.name}: natal ev ${k + 1} sınırı',
              );
          }
          for (final n in natal.planets) {
            for (final entry in orbs.entries) {
              final angle = entry.key;
              final orb = entry.value;
              if (!orb.isFinite ||
                  orb < 0 ||
                  orb > 15 ||
                  angle < 0 ||
                  angle > 180)
                continue;
              final targets = <double>{
                norm(n.longitude + angle),
                if (angle != 0 && angle != 180) norm(n.longitude - angle),
              };
              for (final target in targets) {
                final label = '${p.name} – natal ${n.name} $angle°';
                crossing(
                  a,
                  b,
                  (t) => signedAngle(lon(t) - target),
                  '$label: kesin açı',
                );
                if (orb > 0) {
                  for (final edge in [-orb, orb]) {
                    // Both directions share one Time Maps label. Only cross the union boundary.
                    if (targets.any(
                      (other) =>
                          other != target &&
                          signedAngle(target + edge - other).abs() <= orb,
                    ))
                      continue;
                    double fn(DateTime t) =>
                        signedAngle(lon(t) - target - edge);
                    final entering = edge < 0 ? fn(b) > fn(a) : fn(b) < fn(a);
                    crossing(
                      a,
                      b,
                      fn,
                      '$label: ${entering ? 'orb girişi' : 'orb çıkışı'}',
                    );
                  }
                }
              }
            }
          }
        }
      }
      a = b;
      cache.clear();
    }
    events.sort((a, b) => a.utc.compareTo(b.utc));
    return events;
  }
}
