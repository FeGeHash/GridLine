import '../core/providers/standings_provider.dart';
import '../widgets/team_driver_card.dart';
import 'paywall_screen.dart';
import 'settings_screen.dart';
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
                                            style: FilledButton.styleFrom(
                                                minimumSize: const Size(0, 46),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6))),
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
                                            style: OutlinedButton.styleFrom(
                                                minimumSize: const Size(0, 46),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            6))),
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
                                            'Choose a design, then tap Add to home screen.'),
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
                                      ]))),
                          if (!inTour)
                            const SliverToBoxAdapter(child: _TeamGallery()),
                          if (design != null)
                            SliverToBoxAdapter(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                  const Padding(
                                      padding: EdgeInsets.all(18),
                                      child: Text('YOUR LAYOUTS')),
                                  CustomDashboard(design: design)
                                ])),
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
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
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
                                width: 146, excludeFromSemantics: true),
                            Image.asset('assets/images/wordmark_line.png',
                                width: 146,
                                color: theme.colorScheme.primary,
                                excludeFromSemantics: true),
                          ])),
                    ],
                  ))),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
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

class _TeamGallery extends StatefulWidget {
  const _TeamGallery();
  @override
  State<_TeamGallery> createState() => _TeamGalleryState();
}

class _TeamGalleryState extends State<_TeamGallery> {
  String selected = 'Halo';
  @override
  Widget build(BuildContext context) {
 final release=context.watch<StandingsProvider>().career.tag;
    final unlocked = context
        .watch<ProProvider>()
        .isFeatureAvailable(ProFeature.premiumWidgetDesigns);
    final hasDriver =
        context.watch<FavoritesProvider>().favoriteDriverId != null;
    final theme = Theme.of(context);
    return Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Text('Team colors', style: theme.textTheme.titleLarge)),
            Container(
                decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(7)),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                child: Text('PRO',
                    style: TextStyle(
                        color: theme.colorScheme.onPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)))
          ]),
          const SizedBox(height: 6),
          Text(
              hasDriver
                  ? 'All themes follow your favorite driver’s team.'
                  : 'Previewing Max Verstappen. Pick a driver to change the previews.',
              style: theme.textTheme.bodySmall),
          Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                  onPressed: () => showModalBottomSheet(
                      context: context,
                      useSafeArea: true,
                      isScrollControlled: true,
                      builder: (_) => const DriverPicker()),
                  icon: const Icon(Icons.swap_horiz_rounded),
                  label: Text(hasDriver
                      ? 'Change favorite driver'
                      : 'Choose favorite driver'))),
          Wrap(spacing: 7, runSpacing: 3, children: [
            for (final name
                in TeamCardStyle.values.map((s) => s.collection).toSet())
              ChoiceChip(
                  label: Text(name),
                  selected: selected == name,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => selected = name))
          ]),
          if (selected == 'Career') ...[
            const SizedBox(height: 8),
            Text('Grand Prix totals from F1DB $release. Sprints excluded.',
                style: theme.textTheme.bodySmall),
            Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                    icon: const Icon(Icons.info_outline, size: 16),
                    label: const Text('F1DB data and license'),
                    onPressed: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                                scrollable: true,
                                title: const Text('Career totals'),
                                content: SelectableText(
                                    'Grand Prix wins, pole positions, podium finishes and race starts. Entries without a start are excluded. A dash means no data is available.\n\nAdapted from F1DB $release for the GridLine roster.\nhttps://github.com/f1db/f1db/releases/tag/$release\n\nCC BY 4.0\nhttps://creativecommons.org/licenses/by/4.0/'),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text('Close'))
                                ]))))
          ],
          for (final style in TeamCardStyle.values
              .where((s) => s.collection == selected)) ...[
            Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 9),
                child: Row(children: [
                  Text(
                      selected == 'Original'
                          ? style.title
                          : style.compact
                              ? 'Square'
                              : 'Wide',
                      style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(style.size, style: theme.textTheme.bodySmall)
                ])),
            Center(
                child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: style.compact ? 190 : 400),
                    child: MediaQuery.withNoTextScaling(
                        child: TeamDriverCard(style)))),
            const SizedBox(height: 9),
            if (unlocked)
              Center(
                  child:
                      PinButton(key: ValueKey(style.key), widgetId: style.key)),
            const SizedBox(height: 7)
          ],
          if (!unlocked)
            OutlinedButton.icon(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PaywallScreen())),
                icon: const Icon(Icons.lock_outline, size: 18),
                label: const Text('Unlock team widgets')),
          const SizedBox(height: 12),
          const Divider()
        ]));
  }
}
