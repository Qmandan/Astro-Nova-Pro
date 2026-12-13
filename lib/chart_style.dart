import 'package:flutter/material.dart';

/// Rendering preferences only; no astronomical settings.
@immutable
class ChartStyle {
  final Color background, labelBackground, line, text, muted, zodiac, axis, hardAspect, softAspect, pointer;
  const ChartStyle({
    required this.background, required this.labelBackground,
    required this.line, required this.text, required this.muted,
    required this.zodiac, required this.axis, required this.hardAspect,
    required this.softAspect, required this.pointer,
  });
  static const dark = ChartStyle(
    background: Color(0xff101726), labelBackground: Color(0xff172136),
    line: Colors.white38, text: Colors.white, muted: Colors.white70,
    zodiac: Colors.amber, axis: Colors.lightBlueAccent,
    hardAspect: Colors.redAccent, softAspect: Colors.lightBlueAccent,
    pointer: Colors.pinkAccent,
  );
  static const light = ChartStyle(
    background: Color(0xfff5f7fa), labelBackground: Colors.white,
    line: Color(0xff8995a5), text: Color(0xff182438), muted: Color(0xff536278),
    zodiac: Color(0xff805b16), axis: Color(0xff235b99),
    hardAspect: Color(0xffb52636), softAspect: Color(0xff235b99),
    pointer: Color(0xffa51c65),
  );
}
