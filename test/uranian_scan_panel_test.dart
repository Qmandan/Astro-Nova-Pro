import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:astro_nova_pro/uranian_formula_panel.dart';
import 'package:astro_nova_pro/uranian_automatic_contacts.dart';
import 'package:astro_nova_pro/uranian_contacts.dart';

void main(){
 testWidgets('Preset scan passes UTC dates and displays classified contacts',(tester) async {
  SharedPreferences.setMockInitialValues({});
  var calls=0;
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:UranianFormulaPanel(
   positions:const {'a':10,'b':20},
   scan:(start,end,formula,target,speed,acceleration) async {
    calls++;
    expect(start.isUtc,isTrue);
    expect(start.hour,0);
    expect(start.minute,0);
    expect(end.difference(start),const Duration(days:1));
    expect(target,isNull);
    expect(formula.dial,90);
    expect(speed,100);
    expect(acceleration,100);
    return AutomaticUranianContacts([UranianContact(start,89,kind:UranianContactKind.ingress),UranianContact(start.add(const Duration(hours:1)),90),UranianContact(start.add(const Duration(hours:2)),91,kind:UranianContactKind.egress)],[],[(start,end)]);
   },
  )))));
  await tester.tap(find.text('Özel Uranyen formül'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Hazır formüller'));
  await tester.pumpAndSettle();
  final scan=find.text('Tarih aralığında tara');
  await tester.ensureVisible(scan);
  await tester.tap(scan);
  await tester.pumpAndSettle();
  expect(find.text('Temas tarih aralığı (UTC)'),findsOneWidget);
  await tester.tap(find.text('Tara'));
  await tester.pumpAndSettle();
  expect(calls,1);
  expect(find.text('3 temas'),findsOneWidget);
  expect(find.text('1.0000°'),findsNWidgets(2));
  expect(find.text('0.0000°'),findsOneWidget);
  expect(find.text('Orb çıkış'),findsOneWidget);
  expect(find.text('Orb giriş'),findsOneWidget);
  expect(find.text('Eksiksizlik doğrulanmadı. Belirsiz bölge: 1'),findsOneWidget);
  await tester.tap(find.text('Kapat'));
  await tester.pumpAndSettle();
 });

 testWidgets('Custom scan selects target and rejects invalid bounds',(tester) async {
  SharedPreferences.setMockInitialValues({});
  var calls=0;
  await tester.pumpWidget(MaterialApp(home:Scaffold(body:SingleChildScrollView(child:UranianFormulaPanel(
   positions:const {'a':10,'b':20},
   scan:(start,end,formula,target,speed,acceleration) async {
    calls++;
    expect(target,'b');
    expect(formula.canonicalTerms,{'a':1});
    return const AutomaticUranianContacts([],[],[]);
   },
  )))));
  await tester.tap(find.text('Özel Uranyen formül'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Gösterge ekle'));
  await tester.pumpAndSettle();
  final scan=find.text('b ile tarih aralığında tara');
  await tester.ensureVisible(scan);
  await tester.tap(scan);
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField,'Denklem hız sınırı (°/gün)'),'-1');
  await tester.tap(find.text('Tara'));
  await tester.pumpAndSettle();
  expect(calls,0);
  expect(find.textContaining('Tarama başarısız'),findsOneWidget);
  await tester.ensureVisible(scan);
  await tester.tap(scan);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tara'));
  await tester.pumpAndSettle();
  expect(calls,1);
  expect(find.text('0 temas'),findsOneWidget);
  await tester.tap(find.text('Kapat'));
  await tester.pumpAndSettle();
 });
}
