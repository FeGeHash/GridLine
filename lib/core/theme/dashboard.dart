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

/// Matte editorial surface shared by the app and launcher cards.
BoxDecoration dashboardPanel(Color accent) => BoxDecoration(
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: const Color(0xff343537)),
  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
    colors: [Color(0xff202123), Color(0xff141517)]),
);

class RacingFrame extends StatelessWidget {
  const RacingFrame({super.key, required this.child, this.reverse = false, this.hero = false});
  final Widget child;
  final bool reverse;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: DecoratedBox(
        decoration: dashboardPanel(theme.colorScheme.primary),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(children: [
            if (hero) Positioned.fill(child: CustomPaint(painter: _EditorialStripe(theme.colorScheme.primary))),
            child,
          ]),
        ),
      ),
    );
  }
}

class _EditorialStripe extends CustomPainter {
  const _EditorialStripe(this.accent);
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .79, 0)
      ..lineTo(size.width * .92, 0)
      ..lineTo(size.width * .62, size.height)
      ..lineTo(size.width * .49, size.height)
      ..close();
    canvas.drawPath(path, Paint()..shader = LinearGradient(
      begin: Alignment.topRight, end: Alignment.bottomLeft,
      colors: [accent, accent.withValues(alpha: .28)]
    ).createShader(Offset.zero & size));
  }
  @override
  bool shouldRepaint(_EditorialStripe oldDelegate) => oldDelegate.accent != accent;
}

class EditorialLabel extends StatelessWidget {
  const EditorialLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 20, height: 3, color: Theme.of(context).colorScheme.primary),
    const SizedBox(width: 8),
    Expanded(child: Text(label.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10, letterSpacing: 1.6))),
  ]);
}
