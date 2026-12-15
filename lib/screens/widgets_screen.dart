import '../widgets/editorial_home.dart';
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
import '../widgets/launcher_cards.dart';

class WidgetsScreen extends StatelessWidget {
  final bool main;
  const WidgetsScreen({super.key, this.main = false, this.inTour = false, this.onOpenWidgets});
  final VoidCallback? onOpenWidgets;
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
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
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
                          const SliverToBoxAdapter(child: EditorialRaceHero()),
                          SliverToBoxAdapter(child: EditorialQuickLinks(onOpenWidgets: onOpenWidgets ?? edit)),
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
                          const SliverToBoxAdapter(child: EditorialSummary()),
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
                                            'Hold an empty spot on your home screen, then choose Widgets → GRIDLINE. Add as many cards as you like.'),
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
                          const SliverToBoxAdapter(
                              child: FavoriteDriverCard(launcher: true)),
                          const SliverToBoxAdapter(child: MonacoWeekend()),
                          const SliverToBoxAdapter(
                              child: MonacoWeekend(sessions: true)),
                          const SliverToBoxAdapter(child: LauncherStandings()),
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
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.double_arrow_rounded, color: theme.colorScheme.primary, size: 33),
                        const SizedBox(width: 8),
                        const Text('GRIDLINE', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: .2)),
                      ]),
                      const SizedBox(height: 2),
                      Text(
                        'YOUR RACE. YOUR GRID.',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.5),
                          letterSpacing: 1.8,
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
