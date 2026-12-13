import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astro_nova_pro/profiles.dart';
import 'package:astro_nova_pro/historical_time.dart';
import 'package:astro_nova_pro/historical_calendar.dart';

void main() {
  final zones = HistoricalTime(
    '{"start":0,"end":2000000000,"zones":{"UTC":[[0,0]]}}',
  );
  final legacy = jsonEncode([
    {
      'fields': ['A', '2000-01-01 00:00', 'UTC', '0', '0', 'memo'],
    },
  ]);
  final book = ProfileBook.decode(legacy);
  BirthInput input({
    String name = 'A',
    String date = '2000-01-01 00:00',
    String lat = '0',
  }) => BirthInput(
    [name, date, 'UTC', lat, '0', 'memo', ''],
    CivilCalendar.gregorian,
    zones,
  );
  test('legacy migration restart, favorite and notes', () async {
    SharedPreferences.setMockInitialValues({'profiles': legacy});
    final prefs = await SharedPreferences.getInstance();
    final saved = ProfileBook.read(prefs).toggle('legacy-0');
    final edited = ProfileBook(
      saved.rows,
      'legacy-0',
    ).upsert(input(), 'P', 'group');
    await edited.write(prefs);
    await prefs.reload();
    final after = ProfileBook.read(prefs);
    expect(after.current!['fields'][5], 'memo');
    expect(after.search('group', true).length, 1);
    expect(prefs.getString('profiles'), legacy);
    expect(after.remove(after.active!).current, isNull);
  });
  test('merge is idempotent and preserves active selection', () {
    final other = ProfileBook([], null).upsert(input(name: 'B'), 'P', '');
    final merged = other.merge(legacy, zones).merge(legacy, zones);
    expect(merged.active, other.active);
    expect(merged.rows.length, 2);
  });
  test(
    'corruption, conflicting notes, duplicate and future schema rejected',
    () {
      for (final raw in [
        '{',
        '{"version":3}',
        legacy.replaceFirst('memo', 'changed'),
        legacy.replaceFirst('UTC', 'Unknown'),
      ]) {
        expect(() => book.merge(raw, zones), throwsFormatException);
      }
      expect(
        () => book.upsert(input(date: '01.01.2000 - 00:00'), 'P', ''),
        throwsFormatException,
      );
      expect(book.rows.single['fields'][5], 'memo');
    },
  );
  test('invalid civil dates and coordinates', () {
    expect(input(date: '2001-02-29 00:00').validate, throwsFormatException);
    expect(input(lat: 'NaN').validate, throwsFormatException);
    expect(input().utc(), DateTime.utc(2000));
  });
  test('older profile completion rejected', () async {
    final r = Revision();
    final old = r.next();
    final pending = Future(() => r.accept(old));
    final latest = r.next();
    expect(await pending, isFalse);
    expect(r.accept(latest), isTrue);
  });
}
