import 'package:flutter_test/flutter_test.dart';
import '../lib/historical_calendar.dart';
void main(){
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
