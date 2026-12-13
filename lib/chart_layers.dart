import 'ephemeris.dart';

/// Display-only snapshot. Never changes the astronomical calculation result.
enum ChartLayerKind {
  natal,
  transit,
  secondaryProgression,
  solarArc,
  solarReturn,
  lunarReturn,
  relationship,
  composite,
  davison,
  other,
}

class ChartLayer {
  final String id, label;
  final ChartLayerKind kind;
  final DateTime utc;
  final List<Planet> planets;
  final List<double> houses;
  final double asc, mc;
  final double? vertex;
  final EngineSettings settings;

  ChartLayer.fromChart({
    required this.id,
    required this.label,
    required this.kind,
    required this.utc,
    required ChartData chart,
  }) : planets = List<Planet>.unmodifiable(chart.planets),
       houses = List<double>.unmodifiable(chart.houses),
       asc = chart.asc,
       mc = chart.mc,
       vertex = chart.vertex,
       settings = chart.settings {
    if (id.trim().isEmpty || label.trim().isEmpty || !utc.isUtc) {
      throw ArgumentError('Chart layer requires identity, label and UTC epoch');
    }
    if (houses.length != 12 ||
        !asc.isFinite ||
        !mc.isFinite ||
        (vertex != null && !vertex!.isFinite) ||
        houses.any((v) => !v.isFinite) ||
        planets.any((p) => !p.longitude.isFinite || !p.speed.isFinite)) {
      throw ArgumentError('Invalid chart layer coordinates');
    }
  }
}

class ChartLayers {
  final List<ChartLayer> layers;
  final String referenceId;
  ChartLayers(Iterable<ChartLayer> layers, {required this.referenceId})
    : layers = List<ChartLayer>.unmodifiable(layers) {
    if (this.layers.isEmpty ||
        this.layers.length > 3 ||
        this.layers.map((l) => l.id).toSet().length != this.layers.length ||
        !this.layers.any((l) => l.id == referenceId)) {
      throw ArgumentError(
        'Expected one to three distinct layers and a valid reference',
      );
    }
    if (this.layers.any(
      (l) => l.settings.ayanamsa != reference.settings.ayanamsa,
    )) {
      throw ArgumentError(
        'Mixed zodiac frames require explicit coordinate conversion',
      );
    }
  }
  ChartLayer get reference => layers.firstWhere((l) => l.id == referenceId);
}

/// Shared zodiac identity, independent of renderer and chart orientation.
const zodiacGlyphs = [
  '♈', '♉', '♊', '♋', '♌', '♍', '♎', '♏', '♐', '♑', '♒', '♓',
];

/// Request monochrome text presentation for zodiac and planetary symbols.
/// Actual glyph coverage must still be verified on the target device.
String chartTextPresentation(String value) => value.runes.map((r) {
  final symbol = String.fromCharCode(r);
  return zodiacGlyphs.contains(symbol) || chartGlyphs.containsValue(symbol)
      ? '$symbol\uFE0E'
      : symbol;
}).join();

const chartGlyphs = {
  'Güneş': '☉',
  'Ay': '☽',
  'Merkür': '☿',
  'Venüs': '♀',
  'Mars': '♂',
  'Jüpiter': '♃',
  'Satürn': '♄',
  'Uranüs': '♅',
  'Neptün': '♆',
  'Plüton': '♇',
  'Kuzey Ay Düğümü': '☊',
  'Güney Ay Düğümü': '☋',
};
String chartGlyph(String name) => chartGlyphs[name] ?? name;

class ChartMark {
  final ChartLayer layer;
  final String id, name;
  final double longitude;
  final double? speed;
  final int? number;
  final String? detail;
  ChartMark(
    this.layer,
    this.id,
    this.name,
    this.longitude, {
    this.speed,
    this.number,
    this.detail,
  });
  String get key => '${layer.id}/$id';
  String get symbol => number == null ? chartGlyph(name) : '#$number';
  String get motion =>
      speed == null
          ? ''
          : speed! < 0
          ? ' ℞'
          : speed == 0
          ? ' • Durağan'
          : ' • Direkt';
}

Iterable<ChartMark> coreMarks(ChartLayer l) sync* {
  for (final p in l.planets) {
    yield ChartMark(
      l,
      'planet:${p.name}',
      p.name,
      p.longitude,
      speed:
          [ChartLayerKind.solarArc, ChartLayerKind.composite].contains(l.kind)
              ? null
              : p.speed,
    );
  }
  if (l.vertex case final v?) {
    yield ChartMark(l, 'point:Vertex', 'Vertex', v);
    yield ChartMark(l, 'point:AntiVertex', 'AntiVertex', (v + 180) % 360);
  }
  if (!l.planets.any((p) => p.name == 'Güney Ay Düğümü')) {
    for (final p in l.planets.where((p) => p.name == 'Kuzey Ay Düğümü')) {
      final south = southLunarNode(p);
      yield ChartMark(
        l,
        'planet:${south.name}',
        south.name,
        south.longitude,
        speed:
            [ChartLayerKind.solarArc, ChartLayerKind.composite].contains(l.kind)
                ? null
                : south.speed,
      );
    }
  }
  yield ChartMark(l, 'point:ASC', 'ASC', l.asc);
  yield ChartMark(l, 'point:MC', 'MC', l.mc);
  if (l.settings.ayanamsa == null)
    yield ChartMark(l, 'point:Aries', 'Aries', 0);
}
