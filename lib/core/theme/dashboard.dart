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

/// A narrow specular edge over a wider, softer pool of team light.
class RacingFrame extends StatelessWidget {
  const RacingFrame(
      {super.key,
      required this.child,
      this.reverse = false,
      this.hero = false});
  final Widget child;
  final bool reverse;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: CustomPaint(
        foregroundPainter: _EdgeLight(accent, reverse),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: CustomPaint(
              painter: _PanelLight(accent, hero, reverse), child: child),
        ),
      ),
    );
  }
}

class _EdgeLight extends CustomPainter {
  const _EdgeLight(this.accent, this.reverse);
  final Color accent;
  final bool reverse;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, const Radius.circular(18));
    final paint = Paint()..style = PaintingStyle.stroke;
    paint.shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white54, Colors.white12, Colors.white24])
        .createShader(rect);
    canvas.drawRRect(shape, paint);
    for (final corner in reverse
        ? [Alignment.topLeft, Alignment.bottomRight]
        : [Alignment.bottomLeft, Alignment.topRight]) {
      paint.shader = RadialGradient(
          center: corner,
          radius: .36,
          colors: [accent, accent.withValues(alpha: 0)]).createShader(rect);
      paint.strokeWidth = 6;
      paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
      canvas.drawRRect(shape, paint);
      paint.maskFilter = null;
      paint.strokeWidth = 1.6;
      paint.shader = RadialGradient(center: corner, radius: .32, colors: [
        Color.lerp(accent, Colors.white, .45)!,
        accent,
        accent.withValues(alpha: 0)
      ], stops: const [
        0,
        .3,
        1
      ]).createShader(rect);
      canvas.drawRRect(shape, paint);
    }
  }

  @override
  bool shouldRepaint(_EdgeLight old) =>
      accent != old.accent || reverse != old.reverse;
}

class _PanelLight extends CustomPainter {
  const _PanelLight(this.accent, this.hero, this.reverse);
  final Color accent;
  final bool hero;
  final bool reverse;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawColor(const Color(0xff050507), BlendMode.srcOver);
    final paint = Paint();
    paint.shader = RadialGradient(
        center: hero
            ? Alignment.center
            : reverse
                ? Alignment.topLeft
                : Alignment.bottomLeft,
        radius: hero ? .82 : .64,
        colors: [
          accent.withValues(alpha: hero ? .42 : .22),
          Colors.transparent
        ]).createShader(rect);
    canvas.drawRect(rect, paint);
    if (hero || reverse) {
      final start = Offset(size.width * (hero ? .13 : .78), size.height);
      final end = Offset(size.width * (hero ? .89 : 1.16), 0);
      paint.shader = LinearGradient(colors: [
        accent.withValues(alpha: .65),
        Colors.transparent,
        accent.withValues(alpha: .18)
      ]).createShader(rect);
      paint.strokeWidth = 1.4;
      canvas.drawLine(start, end, paint);
      paint.strokeWidth = 14;
      paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
      canvas.drawLine(start, end, paint);
      if (hero) {
        paint.maskFilter = null;
        paint.shader = null;
        paint.color = accent.withValues(alpha: .8);
        paint.strokeWidth = 1.3;
        canvas.drawLine(
            Offset(size.width * .72, 70), Offset(size.width * .68, 174), paint);
      }
    } else {
      canvas.translate(size.width * .82, 0);
      canvas.skew(-.65, 0);
      paint.shader = null;
      paint.color = Colors.white.withValues(alpha: .025);
      for (int y = 0; y < size.height / 24; y++) {
        for (int x = 0; x < 4; x++) {
          if ((x + y).isEven)
            canvas.drawRect(Rect.fromLTWH(x * 30.0, y * 24.0, 30, 24), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PanelLight old) =>
      accent != old.accent || hero != old.hero || reverse != old.reverse;
}
