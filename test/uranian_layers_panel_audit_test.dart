import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lib/ephemeris.dart';
import '../lib/uranian_layers_panel.dart';

void main(){
 testWidgets('Bulk selection replaces atomically and survives reopening',(tester) async {
  SharedPreferences.setMockInitialValues({'uranian.layers.asteroids.v1':['1','2']});
  await tester.binding.setSurfaceSize(const Size(1000,2400));
  addTearDown(()=>tester.binding.setSurfaceSize(null));
  final chart=ChartData([Planet('Sun',10,1)],List.generate(12,(i)=>i*30.0),40,130);
  Widget app()=>MaterialApp(home:Scaffold(body:SingleChildScrollView(child:UranianLayersPanel(natal:chart,birth:DateTime.utc(2000),lat:38,lon:27,system:'P'))));
  Future<void> open(String label) async {
   await tester.ensureVisible(find.text(label));
   await tester.tap(find.text(label));await tester.pumpAndSettle();
  }
  await tester.pumpWidget(app());await tester.pumpAndSettle();
  await open('Çok katmanlı Uranyen hesaplama');
  await open('Asteroitler (2)');
  Future<void> import(String raw) async {
   await open('Liste aktar');
   await tester.enterText(find.widgetWithText(TextField,'1, 16, 433, 1181'),raw);
   await tester.tap(find.text('Mevcut seçimi değiştir'));await tester.pumpAndSettle();
   await tester.tap(find.text('Aktar'));await tester.pumpAndSettle();
  }
  await import('16, 433, 433');
  final prefs=await SharedPreferences.getInstance();
  expect(prefs.getStringList('uranian.layers.asteroids.v1'),['16','433']);
  await import('1, invalid, 4');
  expect(prefs.getStringList('uranian.layers.asteroids.v1'),['16','433']);
  expect(find.text('Geçersiz liste; seçim değiştirilmedi'),findsOneWidget);
  await tester.pumpWidget(const SizedBox());await tester.pumpAndSettle();
  await tester.pumpWidget(app());await tester.pumpAndSettle();
  await open('Çok katmanlı Uranyen hesaplama');
  expect(find.text('Asteroitler (2)'),findsOneWidget);
  await open('Asteroitler (2)');
  expect(tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile,'Psyche (16)')).value,isTrue);
  expect(tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile,'Ceres (1)')).value,isFalse);
 });
}
