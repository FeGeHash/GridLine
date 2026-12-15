import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/theme/dashboard.dart';
import '../core/theme/theme_data.dart';

const teams = {
  'ferrari': ('Ferrari', 'red'),
  'mercedes': ('Mercedes', 'turquoise'),
  'mclaren': ('McLaren', 'papaya'),
  'red_bull': ('Red Bull Racing', 'blue'),
  'aston_martin': ('Aston Martin', 'green'),
  'williams': ('Williams', 'sky blue'),
  'alpine': ('Alpine', 'pink'),
  'haas': ('Haas', 'silver'),
  'rb': ('Racing Bulls', 'periwinkle'),
  'audi': ('Audi', 'scarlet'),
  'cadillac': ('Cadillac', 'gold'),
};

class TeamPicker extends StatelessWidget {
  const TeamPicker({super.key, required this.onPicked});
  final VoidCallback onPicked;
  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>();
    return Column(children: [
      const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Choose your favorite team',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
      Expanded(
          child: ListView(children: [
        for (final team in teams.entries)
          ListTile(
              leading: Icon(Icons.circle, color: constructorAccent(team.key)),
              title: Text(team.value.$1),
              selected: favorites.favoriteConstructorId == team.key,
              trailing: favorites.favoriteConstructorId == team.key
                  ? const Icon(Icons.check)
                  : null,
              onTap: () async {
                await favorites.setFavoriteConstructor(team.key);
                if (context.mounted) onPicked();
              })
      ]))
    ]);
  }
}

class FavoriteTeamTile extends StatelessWidget {
  const FavoriteTeamTile({super.key});
  @override
  Widget build(BuildContext context) {
    final id = context.watch<FavoritesProvider>().favoriteConstructorId;
    return ListTile(
        leading: Icon(Icons.flag_rounded, color: constructorAccent(id)),
        title: const Text('Favorite Team'),
        subtitle: Text(teams[id]?.$1 ?? 'Tap to select'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
            context: context,
            useSafeArea: true,
            builder: (ctx) => TeamPicker(onPicked: () => Navigator.pop(ctx))));
  }
}

class AppearanceSelector extends StatelessWidget {
  const AppearanceSelector({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ThemeProvider>();
    final favorite = context.watch<FavoritesProvider>().favoriteConstructorId;
    final accent = Theme.of(context).colorScheme.primary;
    Widget swatch(
            String label, Color color, bool selected, VoidCallback pick) =>
        ChoiceChip(
            label: Text(label),
            avatar: Icon(Icons.circle, color: color, size: 18),
            selected: selected,
            showCheckmark: false,
            selectedColor: color.withValues(alpha: .19),
            side: BorderSide(
                color: selected ? color : Colors.white24,
                width: selected ? 2 : 1),
            onSelected: (_) => pick());
    return Card(
        child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Theme', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                            value: true, label: Text('Based on team')),
                        ButtonSegment(value: false, label: Text('Color'))
                      ],
                      showSelectedIcon: false,
                      selected: {p.followTeam},
                      onSelectionChanged: (v) => p.setFollowTeam(v.single)),
                  const SizedBox(height: 14),
                  if (p.followTeam) ...[
                    Text(favorite == null
                        ? 'Uses your driver’s colors until you choose a team.'
                        : 'Your colors follow your favorite team.'),
                    const FavoriteTeamTile()
                  ] else ...[
                    const Text('Keep this color even when you change teams.'),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      for (final e in teams.entries)
                        swatch(
                            '${e.value.$1} ${e.value.$2}',
                            constructorAccent(e.key)!,
                            p.fixedTeam == e.key,
                            () => p.setTeamColor(e.key)),
                      for (final t in GridLineTheme.values)
                        swatch(
                            t.name,
                            t.accentPrimary,
                            p.fixedTeam == null && p.currentTheme == t,
                            () => p.setTheme(t))
                    ])
                  ],
                  const SizedBox(height: 10),
                  Container(
                      height: 4,
                      decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(4)))
                ])));
  }
}
