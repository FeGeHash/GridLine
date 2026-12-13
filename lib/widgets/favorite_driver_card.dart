import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/theme/theme_data.dart';

class FavoriteDriverCard extends StatelessWidget {
  const FavoriteDriverCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorites = context.watch<FavoritesProvider>();
    final drivers = context.watch<DriversProvider>();
    final standings = context.watch<StandingsProvider>();

    final driverId = favorites.favoriteDriverId;
    final driver = driverId != null
        ? drivers.drivers.firstWhere(
            (d) => d.driverId == driverId,
            orElse: () => drivers.drivers.firstOrNull ?? drivers.drivers.first,
          )
        : null;

    final standing = standings.driverStandings.firstWhere(
      (s) => s.driverId == driverId,
      orElse: () => standings.driverStandings.firstOrNull ??
          DriverStanding(
            position: 0,
            driverId: '',
            driverName: 'No Driver',
            points: 0,
            wins: 0,
          ),
    );

    final teamColor = TeamColors.getColor(driver?.constructorId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'FAVORITE DRIVER',
                      style: theme.textTheme.labelLarge,
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'SEE PROFILE →',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (driver != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Driver number
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driver.displayNumber,
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: teamColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        driver.fullName,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: teamColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            driver.constructorName ?? 'Unknown Team',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Standing info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${standing.position}${_getOrdinalSuffix(standing.position)}',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Championship Position',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${standing.points.toInt()} pts',
                        style: theme.textTheme.headlineMedium,
                      ),
                      Text(
                        'Total Points',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Text(
                    'Select a favorite driver in Settings',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getOrdinalSuffix(int position) {
    if (position >= 11 && position <= 13) return 'th';
    switch (position % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
