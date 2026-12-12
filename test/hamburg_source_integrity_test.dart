import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/hamburg.dart';

void main() {
  final source = File('assets/ephemeris/seorbel.txt').readAsStringSync();
  test('bundled source matches pinned Git blob bytes', () {
    final bytes = File('assets/ephemeris/seorbel.txt').readAsBytesSync();
    final header = utf8.encode('blob ${bytes.length}\u0000');
    expect(sha1.convert([...header, ...bytes]).toString(),
        'b4b49cd2a066db70c5559be24eeba2c68b707643');
  });
  final lines = source.split('\n');
  test('bundled orbital records match all eight pinned identities', () {
    expect(hamburgElementErrors(source), isEmpty);
  });
  for (final name in hamburgNames) {
    final raw = name == 'Vulkanus' ? 'Vulcanus' : name;
    final index = lines.indexWhere((l) => l.split('#').first.split(',').last.trim() == raw);
    test('$name missing, duplicated or altered is rejected independently', () {
      expect(index, greaterThanOrEqualTo(0));
      final missing = [...lines]..removeAt(index);
      expect(hamburgElementErrors(missing.join('\n')).keys, [name]);
      expect(hamburgElementErrors('$source\n${lines[index]}').keys, [name]);
      final corrupt = [...lines];
      final fields = corrupt[index].split(',');
      fields[3] = ' 999.123';
      corrupt[index] = fields.join(',');
      expect(hamburgElementErrors(corrupt.join('\n')).keys, [name]);
    });
  }
  test('record order does not change trusted orbital identity', () {
    expect(hamburgElementErrors(lines.reversed.join('\n')), isEmpty);
  });
  test('native Hamburg coordinates survive records moved beyond first eight', () {
    final dir = Directory.systemTemp.createTempSync('hamburg-reorder-');
    try {
      final file = File('${dir.path}/seorbel.txt');
      file.writeAsStringSync(source);
      final epoch = DateTime.utc(2000, 1, 1, 12);
      final baseline = hamburgPoints(epoch, dir.path);
      expect(baseline.errors, isEmpty);
      expect(baseline.points.length, 8);
      file.writeAsStringSync(lines.reversed.join('\n'));
      final reordered = hamburgPoints(epoch, dir.path);
      expect(reordered.errors, isEmpty);
      expect(reordered.points.length, 8);
      for (var i = 0; i < 8; i++) {
        expect(reordered.points[i].longitude,
            closeTo(baseline.points[i].longitude, 1e-8));
      }
    } finally {
      dir.deleteSync(recursive: true);
    }
  }, skip: Platform.environment['ASTRO_NATIVE_TEST'] != '1');
  test('empty source rejects every Hamburg factor', () {
    expect(hamburgElementErrors('').keys.toSet(), hamburgNames.toSet());
  });
}
