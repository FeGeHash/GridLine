import 'package:flutter/material.dart';

import '../widgets/favorite_driver_card.dart';
import '../widgets/championship_card.dart';
import '../widgets/upcoming_race_card.dart';

class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Subtle checkered pattern background
          _CheckeredBackground(),
          // Top red glow
          Positioned(
            top: -100,
            left: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        // Header
                        SliverToBoxAdapter(child: _buildHeader(context)),
                        // Cards
                        const SliverToBoxAdapter(child: FavoriteDriverCard()),
                        const SliverToBoxAdapter(child: ChampionshipCard()),
                        const SliverToBoxAdapter(child: UpcomingRaceCard()),
                        // Bottom spacing for nav
                        const SliverToBoxAdapter(child: SizedBox(height: 100)),
                      ],
                    ))),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'GRID',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onSurface,
                      letterSpacing: -1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  Text(
                    'LINE',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.primary,
                      letterSpacing: -1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'YOUR RACE. YOUR GRID.',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  letterSpacing: 2.5,
                ),
              ),
            ],
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.5),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  Icons.notifications_outlined,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  size: 22,
                ),
                Positioned(
                  right: 10,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckeredBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
          painter: _CheckeredPainter(Theme.of(context).colorScheme.primary)),
    );
  }
}

class _CheckeredPainter extends CustomPainter {
  const _CheckeredPainter(this.accent);
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = (size.width + size.width.clamp(0, 560)) / 2;
    final streak = Paint()
      ..strokeWidth = 3
      ..color = accent.withValues(alpha: .36);
    for (final offset in [0.0, 13.0]) {
      canvas.drawLine(
          Offset(edge + offset, 60), Offset(edge - 136 + offset, 196), streak);
      canvas.drawLine(Offset(edge - 202 + offset, 0),
          Offset(edge - 300 + offset, 98), streak);
    }
    final paint = Paint()..color = Colors.white.withValues(alpha: .025);
    canvas.skew(-.55, 0);
    const squareSize = 34.0;

    // Limit drawing to viewport for performance
    final maxX = size.width.clamp(0, 2000);
    final maxY = size.height.clamp(0, 190);

    for (double x = 0; x < maxX; x += squareSize) {
      for (double y = 0; y < maxY; y += squareSize) {
        final row = (y / squareSize).floor();
        final col = (x / squareSize).floor();
        if ((row + col) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x, y, squareSize, squareSize),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_CheckeredPainter oldDelegate) =>
      accent != oldDelegate.accent;
}
