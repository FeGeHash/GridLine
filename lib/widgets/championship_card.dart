import '../core/models/standing.dart';
import '../core/theme/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/utils/image_resolver.dart';

class ChampionshipCard extends StatelessWidget {
  const ChampionshipCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final standingsProvider = context.watch<StandingsProvider>();
    final favoritesProvider = context.watch<FavoritesProvider>();
    final top5 = standingsProvider.driverStandingsTop5;
    final favoriteDriverId = favoritesProvider.favoriteDriverId;

    if (top5.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color:
              theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(Icons.leaderboard,
                size: 64,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text('No Standings Data', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Standings will appear once data loads',
                style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }

    return RacingFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          InkWell(
              onTap: () => showModalBottomSheet<void>(
                  context: context,
                  useSafeArea: true,
                  isScrollControlled: true,
                  builder: (context) => SafeArea(
                      child: FractionallySizedBox(
                          heightFactor: .82,
                          child: Column(children: [
                            ListTile(
                                title: const Text('Driver standings'),
                                trailing: IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: () => Navigator.pop(context))),
                            Expanded(
                                child: ListView(children: [
                              for (final d in standingsProvider.driverStandings)
                                _StandingRow(
                                    position: d.position,
                                    driverId: d.driverId,
                                    driverName: d.driverName,
                                    teamName: d.teamName,
                                    points: d.points,
                                    isFavorite: d.driverId == favoriteDriverId)
                            ]))
                          ])))),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 10, 17, 8),
                child: Row(
                  children: [
                    Icon(Icons.sports_score,
                        color: theme.colorScheme.onSurface, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                        child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text('CHAMPIONSHIP',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                )))),
                    const SizedBox(width: 4),
                    const Text(
                      'SEE ALL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, size: 14),
                  ],
                ),
              )),
          const Divider(height: 1, indent: 20, endIndent: 20),
          // Rows
          ...[
            ...top5,
            ...standingsProvider.driverStandings
                .skip(5)
                .where((row) => row.driverId == favoriteDriverId),
          ].map((standing) {
            final isFavorite = standing.driverId == favoriteDriverId;

            return _StandingRow(
              position: standing.position,
              driverId: standing.driverId,
              driverName: standing.driverName,
              teamName: standing.teamName,
              points: standing.points,
              isFavorite: isFavorite,
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  final int position;
  final String driverId;
  final String driverName;
  final String teamName;
  final double points;
  final bool isFavorite;

  const _StandingRow({
    required this.position,
    required this.driverId,
    required this.driverName,
    required this.teamName,
    required this.points,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isFavorite
            ? theme.colorScheme.primary.withValues(alpha: 0.32)
            : Colors.transparent,
        border: isFavorite
            ? Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                width: 1,
              )
            : null,
        boxShadow: isFavorite
            ? [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          // Position
          SizedBox(
            width: 28,
            child: Text(
              '$position',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isFavorite
                    ? Colors.white
                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
              width: 3,
              height: 28,
              color: constructorAccent(teamName) ?? theme.colorScheme.outline),
          const SizedBox(width: 8),
          // Team logo
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImageResolver.teamImage(teamName, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 14),
          // Driver info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  driverName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  teamName,
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          // Points
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${formatStandingPoints(points)}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'pts',
                style: TextStyle(
                  fontSize: 11,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
