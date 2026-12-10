import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import '../lib/historical_time.dart';

void main(){
 final time=HistoricalTime(File('assets/tzdb/transitions.json').readAsStringSync());
 test('historical timezone reference UTC conversions',(){
  final cases=<List<String>>[
   ['Europe/Istanbul','2015-01-15T12:00:00Z','2015-01-15T10:00:00Z'],
   ['Europe/Istanbul','2015-07-15T12:00:00Z','2015-07-15T09:00:00Z'],
   ['Europe/Istanbul','2017-01-15T12:00:00Z','2017-01-15T09:00:00Z'],
   ['Europe/London','2000-01-01T12:00:00Z','2000-01-01T12:00:00Z'],
   ['Europe/London','2024-07-01T12:00:00Z','2024-07-01T11:00:00Z'],
   ['America/New_York','2024-01-01T00:00:01Z','2024-01-01T05:00:01Z'],
   ['Asia/Kolkata','2024-02-29T00:00:01Z','2024-02-28T18:30:01Z'],
   ['Asia/Kathmandu','2024-01-01T00:00:00Z','2023-12-31T18:15:00Z'],
   ['Australia/Sydney','2024-01-01T12:00:00Z','2024-01-01T01:00:00Z'],
   ['Australia/Sydney','2024-07-01T12:00:00Z','2024-07-01T02:00:00Z'],
  ];
  for(final c in cases){
   expect(time.candidates(DateTime.parse(c[1]),c[0]),[DateTime.parse(c[2])],reason:c.join(' '));
  }
 });
 test('DST gaps and folds are explicit',(){
  expect(time.candidates(DateTime.utc(2024,3,10,2,30),'America/New_York'),isEmpty);
  expect(time.candidates(DateTime.utc(2024,11,3,1,30),'America/New_York'),[DateTime.utc(2024,11,3,5,30),DateTime.utc(2024,11,3,6,30)]);
  expect(time.candidates(DateTime.utc(2024,3,31,1,30),'Europe/London'),isEmpty);
  expect(time.candidates(DateTime.utc(2024,10,27,1,30),'Europe/London'),[DateTime.utc(2024,10,27,0,30),DateTime.utc(2024,10,27,1,30)]);
  expect(()=>time.candidates(DateTime.utc(2024),'Invalid/Zone'),throwsFormatException);
 });
}
