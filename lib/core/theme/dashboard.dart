import 'package:flutter/material.dart';

Color? constructorAccent(String? team) {
  const colors = {
    'ferrari': Color(0xffef192a),
    'mclaren': Color(0xffff8700),
    'mercedes': Color(0xff00d2be),
    'red_bull': Color(0xff4779ff),
    'williams': Color(0xff3199ff),
    'aston_martin': Color(0xff20ab86),
    'alpine': Color(0xffff82bc),
    'haas': Color(0xffd9dde1),
    'rb': Color(0xff839cff),
    'racing_bulls': Color(0xff839cff),
    'audi': Color(0xffed4937),
    'cadillac': Color(0xffc7ac82),
    'sauber': Color(0xff60df41),
  };
  return colors[team?.toLowerCase().trim().replaceAll(' ', '_')];
}

BoxDecoration dashboardPanel(Color accent) => BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: accent.withValues(alpha: .42)),
      gradient: LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Color.alphaBlend(accent.withValues(alpha: .18), Colors.black),
          const Color(0xff09090c),
          const Color(0xff111115),
        ],
        stops: const [0, .28, 1],
      ),
    );
