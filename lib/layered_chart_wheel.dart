import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'chart_layers.dart';
import 'chart_style.dart';
import 'analysis.dart';
import 'midpoints.dart';

/// Display geometry only; all longitudes remain in their original zodiac frame.
Offset layeredChartPoint(
  Offset center,
  double radius,
  double longitude,
  double asc,
) {
  final angle = (180 + asc - longitude) * math.pi / 180;
  return center + Offset(math.cos(angle), math.sin(angle)) * radius;
}

const dialPeriods = [360.0, 180.0, 90.0, 45.0, 22.5, 11.25];
double projection(double longitude, double period) =>
    normalize(longitude, period) * 360 / period;

/// Fixed-zero dial geometry, preserving the classical angular direction.
Offset uranianDialPoint(Offset center, double radius, double longitude, double period) {
  final angle = (-90 - projection(longitude, period)) * math.pi / 180;
  return center + Offset(math.cos(angle), math.sin(angle)) * radius;
}

class WheelHit {
  final ChartMark mark;
  final Offset anchor;
  final Rect? box;
  final String text;
  WheelHit(this.mark, this.anchor, this.box, this.text);
  bool contains(Offset p) =>
      (p - anchor).distance <= 13 || (box?.inflate(6).contains(p) ?? false);
}

class LayeredChartWheel extends CustomPainter {
  final ChartLayers data;
  final List<ChartMark> marks;
  final double period, interval, orb;
  final bool uranian;
  final ChartStyle style;
  bool get isDial => uranian || period != 360;
  final double? pointer;
  final Map<int, double> orbs;
  final List<Color> palette;
  static const colors = [
    Colors.amber,
    Colors.lightBlueAccent,
    Colors.greenAccent,
  ];
  LayeredChartWheel(
    this.data, {
    List<ChartMark>? marks,
    this.period = 360,
    this.uranian = false,
    this.style = ChartStyle.dark,
    this.interval = 90,
    this.pointer,
    this.orb = 1,
    this.orbs = const {},
    this.palette = colors,
  }) : marks = List.unmodifiable(marks ?? data.layers.expand(coreMarks));
  bool contact(ChartMark m) =>
      pointer != null && dialDistance(pointer!, m.longitude, interval) <= orb;
  Offset at(Size s, double lon, double r) => isDial
      ? uranianDialPoint(s.center(Offset.zero), s.shortestSide * .435 * r, lon, period)
      : layeredChartPoint(
    s.center(Offset.zero),
    s.shortestSide * .435 * r,
    projection(lon, period),
    projection(data.reference.asc, period),
  );
  Size? _layoutSize;
  List<WheelHit>? _hits;

  // Labels and hit targets share a layout. Unplaced labels retain their anchor.
  List<WheelHit> layout(Size s) {
    if (_layoutSize == s) return _hits!;
    final result = <WheelHit>[];
    final occupied = _Occupancy();
    // A label must not cover another factor’s true longitude.
    for (final m in marks) {
      final outer =
          .815 - data.layers.indexOf(m.layer) * (.55 / data.layers.length);
      occupied.add(
        Rect.fromCircle(center: at(s, m.longitude, outer - .01), radius: 2),
      );
    }
    final band = .55 / data.layers.length;
    for (final m in marks) {
      final outer = .815 - data.layers.indexOf(m.layer) * band;
      final anchor = at(s, m.longitude, outer - .01);
      final short =
          m.symbol.runes.length > 6
              ? '${String.fromCharCodes(m.symbol.runes.take(5))}…'
              : m.symbol;
      final longitude = normalize(m.longitude, isDial ? period : 30);
      final minutes = (longitude * 60).floor();
      final text = '$short${(m.speed ?? 0) < 0 ? "℞" : ""}\n${minutes ~/ 60}°${(minutes % 60).toString().padLeft(2, '0')}′';
      final measured = TextPainter(
        text: TextSpan(text: chartTextPresentation(text), style: const TextStyle(fontFamily: 'Roboto', fontSize: 11)),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      final width = measured.width + 6, height = measured.height + 4;
      measured.dispose();
      Rect? box;
      for (final delta in [0, 5, -5, 10, -10, 15, -15, 20, -20, 25, -25]) {
        final pos = at(s, m.longitude + delta * period / 360, outer - band / 2);
        final rect = Rect.fromCenter(
          center: pos,
          width: width,
          height: height,
        );
        if (!(Offset.zero & s).contains(rect.topLeft) ||
            !(Offset.zero & s).contains(rect.bottomRight) || occupied.overlaps(rect)) continue;
        box = rect;
        occupied.add(rect);
        break;
      }
      result.add(WheelHit(m, anchor, box, text));
    }
    _layoutSize = s;
    return _hits = List.unmodifiable(result);
  }

  int unplacedCount(Size s) => layout(s).where((hit) => hit.box == null).length;

  List<ChartMark> hits(Size s, Offset p) => [
    for (final hit in layout(s))
      if (hit.contains(p)) hit.mark,
  ];
  @override
  void paint(Canvas c, Size s) {
    final center = s.center(Offset.zero), radius = s.shortestSide * .435;
    final ref = data.reference;
    Offset pos(double angle, double r) => at(s, angle, r);
    final line =
        Paint()
          ..style = PaintingStyle.stroke
          ..color = style.line;
    void label(String text, Offset at, Color color, [double size = 11]) {
      final t = TextPainter(
        text: TextSpan(
          text: chartTextPresentation(text),
          style: TextStyle(fontFamily: "Roboto", color: color, fontSize: size),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, at - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }

    for (final r in [1, .83, .265, .19]) {
      c.drawCircle(center, radius * r, line);
    }
    final step = period < 45 ? 0.25 : 1.0;
    for (var i = 0; i * step < period; i++) {
      final a = i * step;
      c.drawLine(
        pos(a, .83),
        pos(
          a,
          i % 10 == 0
              ? 0.90
              : i % 5 == 0
              ? 0.875
              : .85,
        ),
        line,
      );
    }
    const signs = zodiacGlyphs;
    for (var i = 0; i < 12; i++) {
      final a = i * period / 12;
      c.drawLine(pos(a, .83), pos(a, 1), line);
      label(
        !isDial ? signs[i] : '${double.parse(a.toStringAsFixed(4))}°',
        pos(!isDial ? a + 15 : a, .945),
        style.zodiac,
        !isDial ? 16 : 9,
      );
      if (isDial) continue;
      final h = ref.houses[i];
      c.drawLine(pos(h, .83), pos(h, .19), line);
      label(
        '${i + 1}',
        pos(h + norm(ref.houses[(i + 1) % 12] - h) / 2, .226),
        style.muted,
        9,
      );
    }
    if (!isDial) {
      for (final axis in {'ASC': ref.asc, 'MC': ref.mc}.entries) {
        c.drawLine(
          pos(axis.value, .83),
          pos(axis.value + 180, .83),
          Paint()
            ..color = style.axis
            ..strokeWidth = 1.3,
        );
        label(axis.key, pos(axis.value, 1.065), style.text, 9);
        label(axis.key == 'ASC' ? 'DSC' : 'IC', pos(axis.value + 180, 1.065), style.text, 9);
      }
      for (final a in aspects(ref.planets, orbs)) {
        c.drawLine(
          pos(a.a.longitude, .19),
          pos(a.b.longitude, .19),
          Paint()
            ..color =
                [90, 180].contains(a.angle)
                    ? style.hardAspect
                    : style.softAspect,
        );
      }
    }
    if (pointer case final angle?) {
      for (var i = 0; i * interval < period; i++) {
        c.drawLine(
          center,
          pos(angle + i * interval, .83),
          Paint()
            ..color =
                i == 0 ? style.pointer : style.pointer.withAlpha(110)
            ..strokeWidth = i == 0 ? 2.5 : 1,
        );
      }
      c.drawCircle(pos(angle, .83), 4, Paint()..color = style.pointer);
    }
    for (var i = 1; i < data.layers.length; i++) {
      c.drawCircle(
        center,
        radius * (.815 - i * .55 / data.layers.length),
        line,
      );
    }
    final missing = unplacedCount(s);
    if (missing > 0) {
      label('$missing etiket listede', Offset(center.dx, s.height - 8), style.muted, 10);
    }
    for (final hit in layout(s)) {
      final requested = palette[data.layers.indexOf(hit.mark.layer)];
      // Preserve the selected layer hue where possible, but enforce readable
      // contrast against the actual chart background, not the app theme.
      final background = style.background;
      double contrast(Color a, Color b) {
        final x = a.computeLuminance(), y = b.computeLuminance();
        return (math.max(x, y) + .05) / (math.min(x, y) + .05);
      }
      var color = requested;
      for (var step = 1; step <= 20 && contrast(color, background) < 4.5; step++) {
        color = Color.lerp(requested, style.text, step / 20)!;
      }
      c.drawCircle(hit.anchor, 2.5, Paint()..color = color);
      if (contact(hit.mark)) {
        c.drawCircle(
          hit.anchor,
          5,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = style.pointer,
        );
      }
      if (hit.box case final box?) {
        c.drawLine(
          hit.anchor,
          box.center,
          Paint()
            ..color = color.withAlpha(125)
            ..strokeWidth = .7,
        );
        label(hit.text, box.center, color, 11);
      }
    }
  }

  @override
  bool shouldRepaint(LayeredChartWheel old) => old != this;
}

// Index exact rectangles in local cells. Dense catalogs no longer scan every
// anchor for each candidate. The final overlap test and placement order stay
// identical to the original greedy layout.
class _Occupancy {
  final _cells = <(int, int), List<Rect>>{};
  static int cell(double x) => (x / 24).floor();
  void add(Rect r) {
    for (int x = cell(r.left); x <= cell(r.right); x++) {
      for (int y = cell(r.top); y <= cell(r.bottom); y++) {
        (_cells[(x, y)] ??= []).add(r);
      }
    }
  }

  bool overlaps(Rect r) {
    for (int x = cell(r.left); x <= cell(r.right); x++) {
      for (int y = cell(r.top); y <= cell(r.bottom); y++) {
        final bucket = _cells[(x, y)];
        if (bucket != null && bucket.any(r.overlaps)) return true;
      }
    }
    return false;
  }
}
