import 'pro_gallery.dart';
import 'free_tour.dart';
import 'package:flutter/foundation.dart';
import 'duel_screen.dart';
import 'guide.dart';
import '../core/models/roster.dart';
import '../core/theme/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/theme/theme_data.dart';
import 'paywall_screen.dart';
import 'news_screen.dart';
import 'season_archive.dart';
import '../core/utils/image_resolver.dart';
import 'statistics_screen.dart';
import 'race_weekend_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SETTINGS'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance Section
          _SettingsSectionHeader(title: 'Appearance', theme: theme),
          _ThemeSelector(theme: theme),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // Favorites Section
          _SettingsSectionHeader(title: 'Favorites', theme: theme),
          const _FavoriteDriverSelector(),
          const SizedBox(height: 8),
          const _FavoriteTeamSelector(),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // PRO Section
          _ProBannerCard(theme: theme),
          const SizedBox(height: 8),
          OutlinedButton.icon(
              icon: const Icon(Icons.photo_library_outlined),
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProGallery())),
              label: const Text('Show Pro Features')),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          // PRO Features
          _SettingsSectionHeader(title: 'PRO Features', theme: theme),
          _ProFeatureTile(
              title: 'Head to head',
              subtitle: 'Compare any two drivers over shared races',
              icon: Icons.compare_arrows,
              theme: theme,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DuelScreen()))),
          _ProFeatureTile(
            title: 'Advanced Statistics',
            subtitle: 'Driver analytics, comparisons, historical data',
            icon: Icons.analytics,
            theme: theme,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          _ProFeatureTile(
              title: 'Historical seasons',
              subtitle: 'Championships, year comparisons and race results',
              icon: Icons.history,
              theme: theme,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SeasonArchive()))),
          _ProFeatureTile(
            title: 'Race Weekend PRO',
            subtitle: 'Full schedule, session results, reminders',
            icon: Icons.schedule,
            theme: theme,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const RaceWeekendScreen()),
              );
            },
          ),
          _ProFeatureTile(
            title: 'News PRO',
            subtitle: 'Filter stories by driver, team and more',
            icon: Icons.bookmark,
            theme: theme,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const Scaffold(
                    appBar: null,
                    body: SafeArea(
                        child: Column(children: [
                      Align(
                          alignment: Alignment.centerLeft, child: BackButton()),
                      Expanded(child: NewsScreen())
                    ]))))),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),

          _SettingsSectionHeader(title: 'Help & privacy', theme: theme),
          ListTile(
              leading: Icon(Icons.play_circle_outline,
                  color: theme.colorScheme.primary),
              title: const Text('Replay tutorial'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => FreeTour.open(context)),
          for (final item in Guide.values)
            ListTile(
                leading: Icon(item.icon, color: theme.colorScheme.primary),
                title: Text(item.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => GuideScreen(item)))),
          const Divider(),
          // About Section
          _SettingsSectionHeader(title: 'About', theme: theme),
          _SettingsItem(
            title: 'Version',
            subtitle: '1.0.0',
            theme: theme,
          ),
          _SettingsItem(
            title: 'Data Provider',
            subtitle: 'Jolpica F1 API (Free)',
            theme: theme,
          ),
          // Debug PRO unlock (only visible in debug builds)
          if (kDebugMode) _DebugProTile(theme: theme),
          const SizedBox(height: 110),
        ],
      ),
    );
  }
}

class _SettingsSectionHeader extends StatelessWidget {
  final String title;
  final ThemeData theme;

  const _SettingsSectionHeader({
    required this.title,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  final ThemeData theme;

  const _ThemeSelector({required this.theme});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final currentTheme = themeProvider.currentTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Theme'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: GridLineTheme.values.map((themeOption) {
                final isSelected = themeOption == currentTheme;
                return ChoiceChip(
                  label: Text(themeOption.name),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      themeProvider.setTheme(themeOption);
                    }
                  },
                  selectedColor: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  labelStyle: TextStyle(
                    color:
                        isSelected ? Colors.white : theme.colorScheme.onSurface,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteDriverSelector extends StatefulWidget {
  const _FavoriteDriverSelector();

  @override
  State<_FavoriteDriverSelector> createState() =>
      _FavoriteDriverSelectorState();
}

class _FavoriteDriverSelectorState extends State<_FavoriteDriverSelector> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorites = context.watch<FavoritesProvider>();
    final drivers = context.watch<DriversProvider>();
    final standings = context.watch<StandingsProvider>();

    String? driverName;
    String? teamName;
    if (favorites.favoriteDriverId != null) {
      final standing = standings.driverStandings
          .where((s) => s.driverId == favorites.favoriteDriverId)
          .firstOrNull;
      if (standing != null) {
        driverName = standing.driverName;
        teamName = standing.teamName;
      } else {
        final driver = drivers.drivers
            .where((d) => d.driverId == favorites.favoriteDriverId)
            .firstOrNull;
        if (driver != null) {
          driverName = driver.fullName;
          teamName = driver.constructorName;
        }
      }
    }

    final extra = rosterDriver(favorites.favoriteDriverId ?? '');
    driverName ??= extra?.fullName;
    teamName ??= extra?.constructorName;
    return Card(
      child: ListTile(
        leading: Icon(
          Icons.person,
          color: theme.colorScheme.primary,
        ),
        title: const Text('Favorite Driver'),
        subtitle: Text(
          driverName != null
              ? teamName != null
                  ? '$driverName ($teamName)'
                  : driverName
              : 'Tap to select',
          style: theme.textTheme.bodySmall?.copyWith(
            color: driverName != null ? theme.colorScheme.primary : null,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            backgroundColor: const Color(0xff0d0e0f),
            builder: (_) => const DriverPicker()),
      ),
    );
  }
}

class DriverPicker extends StatelessWidget {
  const DriverPicker({super.key, this.onPicked});
  final VoidCallback? onPicked;
  @override
  Widget build(BuildContext context) {
    final standings = context.watch<StandingsProvider>().driverStandings;
    final drivers = context.watch<DriversProvider>().drivers;
    final favorites = context.watch<FavoritesProvider>();
    final accent = Theme.of(context).colorScheme.primary;
    final current = <String, (String, String)>{
      for (final driver in drivers)
        driver.driverId: (driver.fullName, driver.teamName),
      for (final row in standings) row.driverId: (row.driverName, row.teamName),
    }..removeWhere((id, _) =>
        reserveRoster.containsKey(id) ||
        (id == "ocon" && standings.any((row) => row.driverId == "camara")));
    final groups = [
      current,
      for (final roster in [reserveRoster, testRoster])
        {
          for (final entry in roster.entries)
            entry.key: ('${entry.value.$1} ${entry.value.$2}', entry.value.$3)
        }
    ];
    return SafeArea(
        top: false,
        child: FractionallySizedBox(
            heightFactor: onPicked == null ? .82 : 1,
            child: DefaultTabController(
                length: 3,
                child: Column(children: [
                  Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 8, 2),
                      child: Row(children: [
                        const Expanded(
                            child: Text('Favorite driver',
                                style: TextStyle(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800))),
                        if (onPicked == null)
                          IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.close))
                      ])),
                  TabBar(
                      labelPadding: EdgeInsets.zero,
                      indicatorColor: accent,
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white60,
                      tabs: const [
                        Tab(text: 'CURRENT'),
                        Tab(text: 'RESERVE'),
                        Tab(text: 'TEST')
                      ]),
                  Expanded(
                      child: TabBarView(children: [
                    for (final group in groups)
                      Builder(builder: (context) {
                        String surname(String name) => name
                            .split(' ')
                            .last
                            .toLowerCase()
                            .replaceAll('ü', 'u')
                            .replaceAll('é', 'e')
                            .replaceAll('â', 'a');
                        final rows = group.entries.toList()
                          ..sort((a, b) => surname(a.value.$1)
                              .compareTo(surname(b.value.$1)));
                        if (rows.isEmpty)
                          return const Center(
                              child: Text('Driver list unavailable'));
                        return ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: rows.length,
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              final selected =
                                  row.key == favorites.favoriteDriverId;
                              final color =
                                  constructorAccent(row.value.$2) ?? accent;
                              return ListTile(
                                  selected: selected,
                                  selectedColor: Colors.white,
                                  selectedTileColor:
                                      color.withValues(alpha: .16),
                                  leading: CircleAvatar(
                                      backgroundColor: Color.alphaBlend(
                                          color.withValues(alpha: .28),
                                          Colors.black),
                                      child: ClipOval(
                                          child: SizedBox.square(
                                              dimension: 40,
                                              child: FittedBox(
                                                  fit: BoxFit.cover,
                                                  alignment:
                                                      Alignment.topCenter,
                                                  child: ImageResolver
                                                      .heroPortrait(row.key,
                                                          row.value.$1))))),
                                  title: Text(row.value.$1),
                                  subtitle: Text(row.value.$2),
                                  trailing: selected
                                      ? Icon(Icons.check_circle, color: color)
                                      : null,
                                  onTap: () {
                                    favorites.setFavoriteDriver(row.key);
                                    if (onPicked != null) {
                                      onPicked!();
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  });
                            });
                      })
                  ]))
                ]))));
  }
}

class _FavoriteTeamSelector extends StatefulWidget {
  const _FavoriteTeamSelector();

  @override
  State<_FavoriteTeamSelector> createState() => _FavoriteTeamSelectorState();
}

class _FavoriteTeamSelectorState extends State<_FavoriteTeamSelector> {
  static const List<_TeamEntry> _teams = [
    _TeamEntry(id: 'red_bull', name: 'Red Bull Racing'),
    _TeamEntry(id: 'mercedes', name: 'Mercedes'),
    _TeamEntry(id: 'ferrari', name: 'Ferrari'),
    _TeamEntry(id: 'mclaren', name: 'McLaren'),
    _TeamEntry(id: 'aston_martin', name: 'Aston Martin'),
    _TeamEntry(id: 'alpine', name: 'Alpine'),
    _TeamEntry(id: 'williams', name: 'Williams'),
    _TeamEntry(id: 'haas', name: 'Haas'),
    _TeamEntry(id: 'audi', name: 'Audi'),
    _TeamEntry(id: 'cadillac', name: 'Cadillac'),
    _TeamEntry(id: 'rb', name: 'Racing Bulls'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorites = context.watch<FavoritesProvider>();

    final selectedTeam = _teams
        .where((t) => t.id == favorites.favoriteConstructorId)
        .firstOrNull;

    return Card(
      child: ListTile(
        leading: Icon(
          Icons.flag,
          color: theme.colorScheme.primary,
        ),
        title: const Text('Favorite Team'),
        subtitle: Text(
          selectedTeam?.name ?? 'Tap to select',
          style: theme.textTheme.bodySmall?.copyWith(
            color: selectedTeam != null ? theme.colorScheme.primary : null,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showTeamPicker(context, theme, favorites),
      ),
    );
  }

  void _showTeamPicker(
    BuildContext context,
    ThemeData theme,
    FavoritesProvider favorites,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Favorite Team',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _teams.length,
                  itemBuilder: (context, index) {
                    final team = _teams[index];
                    final isSelected =
                        team.id == favorites.favoriteConstructorId;
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: TeamColors.getColor(team.id),
                        child: Text(
                          team.name.substring(0, 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        team.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? theme.colorScheme.primary : null,
                        ),
                      ),
                      trailing: isSelected
                          ? Icon(Icons.check, color: theme.colorScheme.primary)
                          : null,
                      onTap: () {
                        favorites.setFavoriteConstructor(team.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TeamEntry {
  final String id;
  final String name;

  const _TeamEntry({required this.id, required this.name});
}

class _ProBannerCard extends StatelessWidget {
  final ThemeData theme;

  const _ProBannerCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    final proProvider = context.watch<ProProvider>();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.15),
            (theme.colorScheme.tertiary).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [theme.colorScheme.primary, theme.colorScheme.tertiary],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.star, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  proProvider.isPro ? 'PRO Active' : 'Unlock GRIDLINE PRO',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  proProvider.isPro
                      ? 'All premium features unlocked'
                      : 'Statistics, widgets, customization & more',
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PaywallScreen()),
              );
            },
            child: Text(
              proProvider.isPro ? 'Manage' : 'Upgrade',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProFeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final ThemeData theme;
  final VoidCallback? onTap;

  const _ProFeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.theme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final proProvider = context.watch<ProProvider>();
    final isLocked = !proProvider.isPro;

    return Opacity(
      opacity: isLocked ? 0.5 : 1,
      child: Card(
        child: InkWell(
          onTap: isLocked
              ? () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PaywallScreen()),
                  )
              : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                isLocked
                    ? Icon(Icons.lock,
                        size: 16,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.4))
                    : Icon(Icons.arrow_forward_ios,
                        size: 16,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final ThemeData theme;

  const _SettingsItem({
    required this.title,
    required this.subtitle,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

/// Debug-only tile to unlock PRO without payment (testing only)
class _DebugProTile extends StatelessWidget {
  final ThemeData theme;

  const _DebugProTile({required this.theme});

  @override
  Widget build(BuildContext context) {
    final proProvider = context.watch<ProProvider>();

    return Card(
      color: theme.colorScheme.error.withValues(alpha: 0.05),
      child: ListTile(
        leading: Icon(Icons.bug_report, color: theme.colorScheme.error),
        title: Text(
          proProvider.isDevUnlock
              ? 'PRO Unlocked (DEV)'
              : 'Unlock PRO (DEV MODE)',
          style: TextStyle(color: theme.colorScheme.error),
        ),
        subtitle: const Text('Testing only — remove before release'),
        trailing: proProvider.isDevUnlock
            ? TextButton(
                onPressed: () => proProvider.lockPro(),
                child: const Text('Lock'),
              )
            : TextButton(
                onPressed: () => proProvider.unlockDevMode(),
                child: const Text('Unlock'),
              ),
      ),
    );
  }
}
