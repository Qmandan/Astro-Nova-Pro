import 'package:flutter_test/flutter_test.dart';
import '../lib/ephemeris.dart';

void main(){
 test('Lunar node longitudes match Swiss Ephemeris 2.10.03 Moshier references',(){
  final engine=Ephemeris();
  const rows=<List<num>>[
   [1900,260.2569319254726,259.13485384349383],
   [1950,12.476332041346215,12.085834270648814],
   [2000,123.95289541307294,125.04064605661608],
   [2025,0.7777946895564295,1.4709222816981515],
   [2050,239.50895344955183,237.95460458283821],
  ];
  for(final row in rows){
   for(final mode in LunarNodeMode.values){
    final c=EngineSettings(mode:EphemerisMode.moshier,nodeMode:mode).calculate(engine,DateTime.utc(row[0].toInt(),1,1,12),0,0,'W');
    final n=c.planets.firstWhere((p)=>p.name=='Kuzey Ay Düğümü');
    expect(n.longitude,closeTo(row[mode==LunarNodeMode.trueNode?1:2],0.0001),reason:'${row[0]} ${mode.name}');
    expect(c.southNode.longitude,closeTo((n.longitude+180)%360,1e-9));
   }
  }
 });
}
