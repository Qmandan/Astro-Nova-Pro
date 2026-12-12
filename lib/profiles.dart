import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'historical_time.dart';
import 'historical_calendar.dart';

String normalizeBirthInput(String raw) {
  final m = RegExp(
    r'^(\d{2})\.(\d{2})\.(\d{4})\s*-\s*(\d{2}):(\d{2})$',
  ).firstMatch(raw.trim());
  return m == null ? raw.trim() : '${m[3]}-${m[2]}-${m[1]} ${m[4]}:${m[5]}';
}

String displayBirthInput(String raw) {
  final m = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$',
  ).firstMatch(raw.trim());
  return m == null ? raw : '${m[3]}.${m[2]}.${m[1]} - ${m[4]}:${m[5]}';
}

class BirthInput {
  final List<String> fields;
  final CivilCalendar calendar;
  final HistoricalTime historicalTime;
  BirthInput(this.fields, this.calendar, this.historicalTime);
  void validate() {
    if (fields.first.trim().isEmpty)
      throw const FormatException('Profil adı gerekli.');
    final lat = double.tryParse(fields[3]), lon = double.tryParse(fields[4]);
    if (lat == null ||
        lon == null ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat.abs() >= 90 ||
        lon.abs() > 180)
      throw const FormatException('Koordinatlar geçersiz.');
    utc();
  }

  DateTime wallTime() {
    final raw = fields[1].trim();
    final m = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$',
    ).firstMatch(normalizeBirthInput(raw));
    if (m == null) throw FormatException('Tarih biçimi: GG.AA.YYYY - SS:DD');
    final v = List.generate(5, (i) => int.parse(m.group(i + 1)!));
    return calendarWallTime(
      v[0],
      v[1],
      v[2],
      hour: v[3],
      minute: v[4],
      calendar: calendar,
    );
  }

  DateTime utc() {
    final wall = wallTime();
    if (fields[6].trim().isNotEmpty) {
      final offset = int.tryParse(fields[6]);
      if (offset == null)
        throw const FormatException('UTC farkı dakika olmalı.');
      if (offset.abs() > 840) throw FormatException('UTC farkı geçersiz.');
      return wall.subtract(Duration(minutes: offset));
    }
    final matches = historicalTime.candidates(wall, fields[2].trim());
    if (matches.isEmpty)
      throw FormatException(
        'Bu yerel saat mevcut değil (saat ileri alınmış olabilir). Tarihi kontrol edin.',
      );
    if (matches.length > 1)
      throw FormatException(
        'Yerel saat iki kez yaşandı. UTC seçenekleri: ${matches.map((t) => t.toIso8601String()).join(" / ")}. Manuel UTC farkını dakika olarak girin.',
      );
    return matches.single;
  }
}

class Revision {
  int _latest = 0;
  int next() => ++_latest;
  bool accept(int ticket) => ticket == _latest;
}

typedef Profile = Map<String, dynamic>;

class ProfileBook {
  static const key = 'profiles.v2';
  final List<Profile> rows;
  final String? active;
  ProfileBook(this.rows, this.active);
  Profile? get current => rows.where((r) => r['id'] == active).firstOrNull;
  static ProfileBook read(SharedPreferences prefs) =>
      decode(prefs.getString(key) ?? prefs.getString('profiles') ?? '[]');
  String encode() => jsonEncode({'version': 2, 'active': active, 'rows': rows});
  Future<void> write(SharedPreferences prefs) async {
    try {
      if (!await prefs.setString(key, encode())) throw StateError('storage');
    } catch (_) {
      await prefs.reload();
      rethrow;
    }
  }

  static ProfileBook decode(String raw) {
    final decoded = jsonDecode(raw);
    final legacy = decoded is List;
    if (!legacy &&
        (decoded is! Map ||
            decoded['version'] != 2 ||
            decoded['rows'] is! List))
      throw const FormatException();
    final items = legacy ? decoded : decoded['rows'] as List;
    final records = <Profile>[];
    final ids = <String>{};
    for (final item in items) {
      if (item is! Map<String, dynamic> || item['fields'] is! List)
        throw const FormatException();
      final values = List<String>.from(item['fields']);
      if (legacy && values.length == 6) values.add('');
      final row = <String, dynamic>{
        if (legacy) ...{
          'id': 'legacy-${records.length}',
          'calendar': 'gregorian',
          'system': 'P',
          'favorite': false,
          'group': '',
        },
        ...item,
        'fields': values,
      };
      final id = row['id'];
      if (id is! String ||
          id.isEmpty ||
          !ids.add(id) ||
          values.length != 7 ||
          row['favorite'] is! bool ||
          row['group'] is! String ||
          !['P', 'W', 'E', 'K'].contains(row['system']) ||
          !CivilCalendar.values.any((c) => c.name == row['calendar']))
        throw const FormatException();
      records.add(row);
    }
    final selection = legacy ? null : decoded['active'];
    if (selection != null && !ids.contains(selection))
      throw const FormatException();
    return ProfileBook(records, selection);
  }

  Iterable<Profile> search(String text, bool favorites) => rows.where(
    (r) =>
        (!favorites || r['favorite'] == true) &&
        "${r['fields'][0]} ${r['group']}".toLowerCase().contains(
          text.trim().toLowerCase(),
        ),
  );
  ProfileBook toggle(String id) => ProfileBook([
    for (final r in rows)
      if (r['id'] == id) {...r, 'favorite': !r['favorite']} else r,
  ], active);
  ProfileBook remove(String id) => ProfileBook(
    rows.where((r) => r['id'] != id).toList(),
    active == id ? null : active,
  );
  String identity(Profile row) {
    final f = row['fields'] as List;
    return jsonEncode([
      f[0].trim().toLowerCase(),
      normalizeBirthInput(f[1]),
      row['calendar'],
      f[2].trim(),
      double.tryParse(f[3]),
      double.tryParse(f[4]),
      f[6].trim(),
    ]);
  }

  ProfileBook upsert(BirthInput input, String system, String group) {
    input.validate();
    final id = active ?? DateTime.now().microsecondsSinceEpoch.toString();
    final row = <String, dynamic>{
      'favorite': false,
      ...?current,
      'fields': input.fields,
      'system': system,
      'calendar': input.calendar.name,
      'id': id,
      'group': group,
    };
    if (rows.any((r) => r['id'] != active && identity(r) == identity(row)))
      throw const FormatException('Bu profil zaten kayıtlı.');
    return ProfileBook([
      if (active == null) row,
      for (final r in rows)
        if (r['id'] == id) row else r,
    ], id);
  }

  ProfileBook merge(String raw, HistoricalTime zones) {
    final incoming = decode(raw);
    final byId = {for (final r in rows) r['id']: r};
    final people = rows.map(identity).toSet();
    for (final r in incoming.rows) {
      BirthInput(
        List<String>.from(r['fields']),
        CivilCalendar.values.byName(r['calendar']),
        zones,
      ).validate();
      final old = byId[r['id']];
      if (old != null && jsonEncode(old) == jsonEncode(r)) continue;
      if (old != null || !people.add(identity(r)))
        throw const FormatException('Çakışan profil');
      byId[r['id']] = r;
    }
    return ProfileBook(byId.values.toList(), active ?? incoming.active);
  }
}
