import 'ephemeris.dart';

/// Display-only snapshot. Never changes the astronomical calculation result.
enum ChartLayerKind { natal, transit, secondaryProgression, solarArc, solarReturn, lunarReturn, relationship, composite, davison, other }

class ChartLayer {
  final String id, label;
  final ChartLayerKind kind;
  final DateTime utc;
  final List<Planet> planets;
  final List<double> houses;
  final double asc, mc;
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
       settings = chart.settings {
    if (id.trim().isEmpty || label.trim().isEmpty || !utc.isUtc) {
      throw ArgumentError('Chart layer requires identity, label and UTC epoch');
    }
    if (houses.length != 12 || !asc.isFinite || !mc.isFinite ||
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
    if (this.layers.isEmpty || this.layers.length > 3 ||
        this.layers.map((l) => l.id).toSet().length != this.layers.length ||
        !this.layers.any((l) => l.id == referenceId)) {
      throw ArgumentError('Expected one to three distinct layers and a valid reference');
    }
    if (this.layers.any((l) => l.settings.ayanamsa != reference.settings.ayanamsa)) {
      throw ArgumentError('Mixed zodiac frames require explicit coordinate conversion');
    }
  }
  ChartLayer get reference => layers.firstWhere((l) => l.id == referenceId);
}
