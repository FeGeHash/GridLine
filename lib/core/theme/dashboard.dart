import 'package:flutter/material.dart';

Color? constructorAccent(String? team) {
  const colors = {
    'invicta_racing': Color(0xffffff00),
    'hitech': Color(0xffa0b4c8),
    'campos_racing': Color(0xff7c7c7c),
    'dams_lucas_oil': Color(0xff00b4ff),
    'mp_motorsport': Color(0xffff9141),
    'prema_racing': Color(0xfff00000),
    'rodin_motorsport': Color(0xffc3a752),
    'art_grand_prix': Color(0xffaf2f22),
    'aix_racing': Color(0xff64f00f),
    'van_amersfoort_racing': Color(0xffdc4600),
    'trident': Color(0xff6464ff),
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

BoxDecoration raceSurface(BuildContext context, {bool highlight = false}) {
  final scheme = Theme.of(context).colorScheme;
  final base = scheme.surface;
  return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border:
          Border.all(width: .8, color: highlight ? scheme.primary.withValues(alpha: .76) : scheme.outline),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
        Color.lerp(base, highlight ? scheme.primary : Colors.white, highlight ? .16 : .016)!,
        Color.lerp(base, Theme.of(context).scaffoldBackgroundColor, .62)!
      ]));
}

BoxDecoration dashboardPanel(Color accent) => BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
      Color.alphaBlend(accent.withValues(alpha: .105), const Color(0xff212225)),
      const Color(0xff121315)
    ]),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: accent.withValues(alpha: .42), width: .8));

class RacingFrame extends StatelessWidget {
  const RacingFrame({super.key, required this.child, this.reverse = false, this.hero = false});
  final Widget child;
  final bool reverse;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surface,
          gradient: hero
              ? LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, stops: const [
                  0,
                  .57,
                  .572,
                  .63,
                  .632,
                  1
                ], colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.surface,
                  Color.alphaBlend(accent.withValues(alpha: .12), Theme.of(context).colorScheme.surface),
                  Color.alphaBlend(accent.withValues(alpha: .12), Theme.of(context).colorScheme.surface),
                  Color.alphaBlend(accent.withValues(alpha: .42), Theme.of(context).colorScheme.surface),
                  accent
                ])
              : null,
        ),
        child: Stack(children: [
          child,
          Positioned(
              top: 0,
              left: reverse ? null : 0,
              right: reverse ? 0 : null,
              child: ColoredBox(color: accent, child: SizedBox(width: hero ? 88 : 48, height: 3)))
        ]));
  }
}
