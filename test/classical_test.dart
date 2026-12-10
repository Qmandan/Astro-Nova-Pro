import 'package:flutter_test/flutter_test.dart';
import '../lib/classical.dart';
void main(){test('bound boundaries',(){expect(boundRuler(0),'Jüpiter');expect(boundRuler(6),'Venüs');expect(boundRuler(360),'Jüpiter');});test('antiscia involution',(){expect(antiscia(antiscia(23)),23);expect(contraAntiscia(23),337);});test('score and face',(){expect(faceRuler(0),'Mars');expect(essentialScores(0,day:true)['Mars'],6);});}
