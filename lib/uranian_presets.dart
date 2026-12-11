import 'dart:math';
import 'uranian_formula.dart';

enum UranianPreset { contact, midpointContact, midpointPair, equalSums, equalDifferences, planetPicture, reflection }

/// Orb is measured in physical midpoint degrees for midpoint presets,
/// and in equation residual degrees for other presets.
UranianFormula buildUranianPreset(UranianPreset preset,List<String> ids,{double dial=90,double orb=1}){
 if(!const [11.25,22.5,45.0,90.0,180.0,360.0].contains(dial)||!orb.isFinite||orb<0||orb>dial/2)throw ArgumentError('Geçersiz kadran veya orb');
 final coefficients=switch(preset){
  UranianPreset.contact=>[1,-1],
  UranianPreset.midpointContact=>[2,-1,-1],
  UranianPreset.midpointPair=>[1,1,-1,-1],
  UranianPreset.equalSums=>[1,1,-1,-1],
  UranianPreset.equalDifferences=>[1,-1,-1,1],
  UranianPreset.planetPicture=>[1,1,-1,-1],
  UranianPreset.reflection=>[2,-1,-1],
 };
 if(ids.length!=coefficients.length)throw ArgumentError('Geçersiz gösterge sayısı');
 final midpoint=preset==UranianPreset.midpointContact||preset==UranianPreset.midpointPair;
 final period=midpoint?min(360.0,2*dial):dial;
 final tolerance=midpoint?min(period/2,2*orb):orb;
 return UranianFormula(preset.name,[for(var i=0;i<ids.length;i++)FormulaTerm(ids[i],coefficients[i])],dial:period,orb:tolerance);
}
