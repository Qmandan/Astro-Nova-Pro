import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'chart_layers.dart';

/// Display geometry only; all longitudes remain in their original zodiac frame.
Offset layeredChartPoint(Offset center, double radius, double longitude, double asc) {
  final angle = (180 + asc - longitude) * math.pi / 180;
  return center + Offset(math.cos(angle), math.sin(angle)) * radius;
}

class LayeredChartWheel extends CustomPainter {
  final ChartLayers data;
  LayeredChartWheel(this.data);
  static const colors = [Colors.amber, Colors.lightBlueAccent, Colors.greenAccent];
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) * .44;
    if (radius <= 0) return;
    final asc = data.reference.asc;
    Offset at(double lon, double fraction) => layeredChartPoint(center, radius * fraction, lon, asc);
    final outline = Paint()..color = Colors.white54..style = PaintingStyle.stroke;
    void label(String value, Offset position, Color color, double fontSize) {
      final painter = TextPainter(text: TextSpan(text: value, style: TextStyle(color: color, fontSize: fontSize)), textDirection: TextDirection.ltr)..layout();
      painter.paint(canvas, position - Offset(painter.width / 2, painter.height / 2));
      painter.dispose();
    }
    canvas.drawCircle(center, radius, outline);
    canvas.drawCircle(center, radius * .84, outline);
    const signs = ['♈','♉','♊','♋','♌','♍','♎','♏','♐','♑','♒','♓'];
    for (var i = 0; i < 12; i++) {
      canvas.drawLine(at(i * 30.0, .84), at(i * 30.0, 1), outline);
      label(signs[i], at(i * 30.0 + 15, .92), Colors.amber, 16);
    }
    for (final house in data.reference.houses) {
      canvas.drawLine(at(house, .84), at(house, .24), outline);
    }
    final band = .60 / data.layers.length;
    for (var i = 0; i < data.layers.length; i++) {
      final layer = data.layers[i];
      final outer = .84 - i * band;
      final inner = outer - band;
      final color = colors[i];
      canvas.drawCircle(center, radius * inner, outline);
      final occupied = <Rect>[];
      for (final planet in layer.planets) {
        final anchor = at(planet.longitude, outer - .015);
        canvas.drawCircle(anchor, 2, Paint()..color = color);
        final longitude = (planet.longitude % 360 + 360) % 360;
        final degree = longitude % 30;
        final text = TextPainter(text: TextSpan(text: '${planet.name}\n${degree.floor()}°${((degree % 1)*60).floor().toString().padLeft(2,'0')}′', style: TextStyle(color: color, fontSize: 9)), textAlign: TextAlign.center, textDirection: TextDirection.ltr)..layout();
        for (final shift in [0.0,5.0,-5.0,10.0,-10.0,15.0,-15.0,20.0,-20.0]) {
          final pos = at(planet.longitude + shift, (outer + inner) / 2);
          final rect = Rect.fromCenter(center: pos, width: text.width + 3, height: text.height + 3);
          if (occupied.any((r) => r.overlaps(rect))) continue;
          occupied.add(rect);
          canvas.drawLine(anchor, pos, Paint()..color = color..strokeWidth = .5);
          text.paint(canvas, pos - Offset(text.width / 2, text.height / 2));
          break;
        }
        text.dispose();
      }
    }
  }
  @override
  bool shouldRepaint(covariant LayeredChartWheel oldDelegate) => oldDelegate.data != data;
}
