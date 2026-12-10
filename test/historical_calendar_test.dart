import 'package:flutter_test/flutter_test.dart';
import '../lib/historical_calendar.dart';
import '../lib/historical_time.dart';
import 'dart:io';
void main(){
 test('equivalent civil dates resolve to identical UTC with real timezone data',(){
  final tz=HistoricalTime(File('assets/tzdb/transitions.json').readAsStringSync());
  final g=calendarWallTime(2025,1,14,hour:12,minute:30);
  final j=calendarWallTime(2025,1,1,hour:12,minute:30,calendar:CivilCalendar.julian);
  for(final zone in ['Europe/Istanbul','Europe/London','America/New_York','Asia/Kathmandu','Australia/Sydney']){
   expect(tz.candidates(j,zone),tz.candidates(g,zone));
   expect(tz.candidates(j,zone),hasLength(1));
  }
  expect(tz.candidates(j,'Europe/Istanbul').single,DateTime.utc(2025,1,14,9,30));
  expect(j.subtract(const Duration(minutes:345)),DateTime.utc(2025,1,14,6,45));
  final gap=calendarWallTime(2024,3,27,hour:2,minute:30,calendar:CivilCalendar.julian);
  expect(tz.candidates(gap,'America/New_York'),hasLength(1));
  final dstGap=calendarWallTime(2024,2,26,hour:2,minute:30,calendar:CivilCalendar.julian);
  expect(tz.candidates(dstGap,'America/New_York'),isEmpty);
  final fold=calendarWallTime(2024,10,21,hour:1,minute:30,calendar:CivilCalendar.julian);
  expect(tz.candidates(fold,'America/New_York'),hasLength(2));
 });

 test('Gregorian anchors and Julian calendar equivalents',(){
  expect(calendarWallTime(2000,1,1,hour:12),DateTime.utc(2000,1,1,12));
  expect(calendarWallTime(1582,10,4,calendar:CivilCalendar.julian),DateTime.utc(1582,10,14));
  expect(calendarWallTime(1582,10,15),DateTime.utc(1582,10,15));
  expect(calendarWallTime(1917,10,25,calendar:CivilCalendar.julian),DateTime.utc(1917,11,7));
  expect(calendarWallTime(1900,2,29,calendar:CivilCalendar.julian),DateTime.utc(1900,3,13));
  expect(calendarWallTime(2025,1,1,hour:23,minute:59,calendar:CivilCalendar.julian),DateTime.utc(2025,1,14,23,59));
 });
 test('strict civil date validation',(){
  for(final y in [1700,1800,1900,2100]){
   expect(()=>calendarWallTime(y,2,29),throwsFormatException);
   expect(calendarWallTime(y,2,29,calendar:CivilCalendar.julian),isA<DateTime>());
  }
  expect(calendarWallTime(2000,2,29),DateTime.utc(2000,2,29));
  expect(()=>calendarWallTime(2025,4,31),throwsFormatException);
  expect(()=>calendarWallTime(2025,1,1,hour:24),throwsFormatException);
  expect(()=>calendarWallTime(2025,1,1,minute:60),throwsFormatException);
  expect(()=>calendarWallTime(0,1,1),throwsFormatException);
 });
}
