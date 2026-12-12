import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:astro_nova_pro/hamburg.dart';

void main() {
  final source = File('assets/ephemeris/seorbel.txt').readAsStringSync();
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
  test('empty source rejects every Hamburg factor', () {
    expect(hamburgElementErrors('').keys.toSet(), hamburgNames.toSet());
  });
}
