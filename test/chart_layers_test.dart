import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/chart_layers.dart';
import 'package:astro_nova_pro/chart_session.dart';
import 'package:astro_nova_pro/ephemeris.dart';

void main() {
  ChartData chart({Ayanamsa? ayanamsa}) => ChartData(
    [Planet('Sun', 359.5, 1.0)],
    List.generate(12, (i) => i * 30.0), 0, 90,
    settings: EngineSettings(ayanamsa: ayanamsa),
  );
  ChartLayer layer(String id, ChartData data) => ChartLayer.fromChart(
    id: id, label: id, kind: ChartLayerKind.natal,
    utc: DateTime.utc(2000), chart: data,
  );
  test('snapshot does not share mutable lists with calculation', () {
    final source = chart();
    final snapshot = layer('natal', source);
    source.planets.clear();
    source.houses[0] = 123;
    expect(snapshot.planets.single.longitude, 359.5);
    expect(snapshot.houses.first, 0);
    expect(() => snapshot.planets.clear(), throwsUnsupportedError);
    expect(() => snapshot.houses[0] = 45, throwsUnsupportedError);
  });
  test('one to three layers preserve explicit reference and identity', () {
    final a = layer('a', chart());
    final b = layer('b', chart());
    final c = layer('c', chart());
    final input = [a,b,c];
    final stack = ChartLayers(input, referenceId: 'b');
    input.clear();
    expect(stack.layers.length, 3);
    expect(stack.reference, same(b));
    expect(() => stack.layers.clear(), throwsUnsupportedError);
    expect(ChartLayers([a], referenceId: 'a').reference, same(a));
    expect(ChartLayers([a,b], referenceId: 'b').reference, same(b));
    expect(() => ChartLayers([a,a], referenceId: 'a'), throwsArgumentError);
    expect(() => ChartLayers([a,b,c,layer('d',chart())], referenceId: 'a'), throwsArgumentError);
    expect(() => ChartLayers([], referenceId: 'a'), throwsArgumentError);
    expect(() => ChartLayers([a], referenceId: 'missing'), throwsArgumentError);
  });
  test('mixed zodiac frames rejected without coordinate conversion', () {
    final a = layer('a', chart());
    final b = layer('b', chart(ayanamsa: Ayanamsa.lahiri));
    final c = layer('c', chart(ayanamsa: Ayanamsa.raman));
    expect(() => ChartLayers([a,b], referenceId: 'a'), throwsArgumentError);
    expect(() => ChartLayers([b,c], referenceId: 'b'), throwsArgumentError);
    expect(ChartLayers([b,layer('d',chart(ayanamsa: Ayanamsa.lahiri))], referenceId: 'b').layers.length, 2);
  });
  test('invalid layer coordinates rejected', () {
    final bad = chart();
    bad.houses.removeLast();
    expect(() => layer('bad', bad), throwsArgumentError);
    final nonfinite = chart();
    nonfinite.planets.add(Planet('bad', double.nan, 0));
    expect(() => layer('bad', nonfinite), throwsArgumentError);
    expect(() => layer('', chart()), throwsArgumentError);
  });
  test('scene rejects invalid identities, coordinates and foreign layers', () {
    final a = layer('a', chart());
    final b = layer('b', chart());
    final stack = ChartLayers([a, b], referenceId: 'a');
    final valid = ChartMark(a, 'planet:Sun', 'Sun', 359.5);
    final other = ChartMark(b, 'planet:Sun', 'Sun', 0.5);
    final source = [valid, other];
    final scene = ChartScene(stack, source, []);
    source.clear();
    expect(scene.marks, [valid, other]);
    expect(scene.marks.first.longitude, 359.5);
    expect(() => scene.marks.clear(), throwsUnsupportedError);
    for (final invalid in [
      ChartMark(a, '', 'Sun', 0),
      ChartMark(a, 'planet:Sun', '', 0),
      ChartMark(a, 'planet:Sun', 'Sun', double.nan),
      ChartMark(a, 'planet:Sun', 'Sun', double.infinity),
      ChartMark(a, 'planet:Sun', 'Sun', 0, speed: double.nan),
      ChartMark(layer('a', chart()), 'planet:Sun', 'Sun', 0),
    ]) {
      expect(() => ChartScene(stack, [invalid], []), throwsArgumentError);
    }
    expect(() => ChartScene(stack, [valid, valid], []), throwsArgumentError);
  });
}
