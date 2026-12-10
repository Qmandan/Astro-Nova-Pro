import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris_store.dart';

void main(){
 test('operations cannot overlap and preserve submission order',() async {
  final gate=Completer<void>();
  final entered=Completer<void>();
  final events=<int>[];
  final first=EphemerisStore.exclusive(() async {
   events.add(1);entered.complete();await gate.future;events.add(2);
  });
  final second=EphemerisStore.exclusive(() async {events.add(3);return 42;});
  await entered.future;
  expect(events,[1]);
  gate.complete();
  await first;
  expect(await second,42);
  expect(events,[1,2,3]);
 });
 test('failure does not poison subsequent operations',() async {
  final failed=EphemerisStore.exclusive<int>(() async {throw StateError('failure');});
  final checked=expectLater(failed,throwsStateError);
  final next=EphemerisStore.exclusive(() async => 7);
  await checked;
  expect(await next,7);
 });
}
