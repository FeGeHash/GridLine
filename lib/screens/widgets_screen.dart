import 'rewards_screen.dart';
import '../widgets/pin_button.dart';
import 'records_screen.dart';
import 'calendar_screen.dart';
import 'pit_wall.dart';
import 'duel_screen.dart';
import 'alerts_screen.dart';
import 'race_weekend_screen.dart';
import 'season_archive.dart';
import 'package:provider/provider.dart';
import '../core/providers/pro_provider.dart';
import 'widget_studio.dart';
import '../core/providers/favorites_provider.dart';
import 'package:flutter/material.dart';

import '../widgets/favorite_driver_card.dart';
import '../widgets/championship_card.dart';
import '../widgets/launcher_cards.dart';

class WidgetsScreen extends StatelessWidget {
  final bool main;
  const WidgetsScreen({super.key, this.main = false, this.inTour = false});
  final bool inTour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final favorite = context.watch<FavoritesProvider>().favoriteDriverId;
    final layouts = context.watch<LayoutStore>();
    final pro = context
        .watch<ProProvider>()
        .isFeatureAvailable(ProFeature.unlimitedWidgetCustomization);
    final design = pro && !inTour ? layouts.design : null;
    void edit() {
      if (layouts.ready)
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const WidgetStudio()));
    }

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
                        if (main) ...[
                          SliverToBoxAdapter(child: _buildHeader(context)),
                          SliverToBoxAdapter(
                              child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 330),
                                  child: FavoriteDriverCard(
                                      key: ValueKey(favorite)))),
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 8),
                                  child: Row(children: [
                                    Expanded(
                                        child: FilledButton.icon(
                                            onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        const PitWall())),
                                            icon: const Icon(Icons.speed),
                                            label: const Text('Pit Wall'))),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: OutlinedButton.icon(
                                            onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        const RecordsScreen())),
                                            icon: const Icon(
                                                Icons.emoji_events_outlined,
                                                size: 18),
                                            label: const Text('Records')))
                                  ]))),
                          const SliverToBoxAdapter(child: RewardsTile()),
                          const SliverToBoxAdapter(child: ChampionshipCard()),
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(14, 4, 14, 10),
                                  child: Column(children: [
                                    for (final pair in const [
                                      [
                                        (
                                          'Calendar',
                                          Icons.calendar_month_outlined,
                                          SeasonCalendar()
                                        ),
                                        (
                                          'Head to head',
                                          Icons.compare_arrows,
                                          DuelScreen()
                                        )
                                      ],
                                      [
                                        (
                                          'Seasons',
                                          Icons.history,
                                          SeasonArchive()
                                        ),
                                        (
                                          'Race weekend',
                                          Icons.flag_outlined,
                                          RaceWeekendScreen()
                                        )
                                      ]
                                    ])
                                      Row(children: [
                                        for (final entry in pair)
                                          Expanded(
                                              child: TextButton.icon(
                                                  onPressed: () =>
                                                      Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                              builder: (_) =>
                                                                  entry.$3)),
                                                  icon:
                                                      Icon(entry.$2, size: 18),
                                                  label: Text(entry.$1)))
                                      ])
                                  ]))),
                          const SliverToBoxAdapter(child: MonacoWeekend()),
                        ] else ...[
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(18, 24, 18, 12),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('WIDGETS',
                                            style: theme.textTheme.titleLarge),
                                        const SizedBox(height: 12),
                                        const Text(
                                            'Choose a widget below and confirm its placement on your home screen.'),
                                        const SizedBox(height: 16),
                                        if (!inTour)
                                          FilledButton.icon(
                                              onPressed:
                                                  layouts.ready ? edit : null,
                                              icon: Icon(pro
                                                  ? Icons.tune
                                                  : Icons.lock_outline),
                                              label: const Text(
                                                  'Widget Studio  •  PRO')),
                                        if (design != null)
                                          const Padding(
                                              padding: EdgeInsets.only(top: 18),
                                              child: Text('YOUR LAYOUTS')),
                                      ]))),
                          if (design != null)
                            SliverToBoxAdapter(
                                child: CustomDashboard(design: design)),
                          const SliverToBoxAdapter(
                              child: Padding(
                                  padding: EdgeInsets.all(18),
                                  child: Text('HOME SCREEN PRESETS'))),
                          for (final entry in launcherPresets.entries)
                            SliverToBoxAdapter(
                                child: Column(children: [
                              entry.value,
                              PinButton(widgetId: entry.key),
                              const SizedBox(height: 16)
                            ])),
                        ],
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
      padding: const EdgeInsets.fromLTRB(21, 28, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                          label: 'GridLine',
                          child: Stack(children: [
                            Image.asset('assets/images/wordmark_grid.png',
                                width: 186, excludeFromSemantics: true),
                            Image.asset('assets/images/wordmark_line.png',
                                width: 186,
                                color: theme.colorScheme.primary,
                                excludeFromSemantics: true),
                          ])),
                      const SizedBox(height: 2),
                      Text(
                        'YOUR RACE. YOUR GRID.',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                          letterSpacing: 2.5,
                        ),
                      ),
                    ],
                  ))),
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
            child: const DriverBell(),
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
      child: RepaintBoundary(
          child: CustomPaint(
              painter:
                  _CheckeredPainter(Theme.of(context).colorScheme.primary))),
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
