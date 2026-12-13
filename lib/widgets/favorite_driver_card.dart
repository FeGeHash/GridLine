import '../core/theme/dashboard.dart';
import '../screens/settings_screen.dart';
import '../core/models/standing.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/utils/image_resolver.dart';

class FavoriteDriverCard extends StatelessWidget {
  const FavoriteDriverCard({super.key, this.launcher = false});
  final bool launcher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favoritesProvider = context.watch<FavoritesProvider>();
    final driversProvider = context.watch<DriversProvider>();
    final standingsProvider = context.watch<StandingsProvider>();
    final favoriteDriverId = favoritesProvider.favoriteDriverId;

    if (favoriteDriverId == null) {
      return _buildEmptyState(context);
    }

    final standing = standingsProvider.driverStandings
        .where((s) => s.driverId == favoriteDriverId)
        .firstOrNull;
    final driver = driversProvider.getDriverById(favoriteDriverId);
    final fullName = driver?.fullName ?? standing?.driverName;
    if (fullName == null) return _buildEmptyState(context);
    final position = standing?.position;
    final team = standing?.constructorName ?? driver?.constructorName;
    final points = standing?.points;
    final number = driver?.permanentNumber ?? standing?.driverNumber ?? '-';
    return RacingFrame(
        hero: true,
        child: SizedBox(
            height: 216,
            child: Stack(children: [
              Positioned.fill(
                  child: Align(
                      alignment: const Alignment(-.12, 1),
                      child: ImageResolver.heroPortrait(
                          favoriteDriverId, fullName))),
              // Content overlay
              Positioned(
                left: 20,
                top: 16,
                right: 20,
                child: Row(
                  children: [
                    Icon(Icons.star,
                        color: theme.colorScheme.primary, size: 18),
                    const SizedBox(width: 8),
                    const Expanded(
                        child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'FAVORITE DRIVER',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ))),
                    if (!launcher) ...[
                      InkWell(
                          onTap: () => showModalBottomSheet<void>(
                              context: context,
                              useSafeArea: true,
                              isScrollControlled: true,
                              builder: (_) => const DriverPicker()),
                          child: const Text(
                            'CHANGE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          )),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward, size: 14)
                    ],
                  ],
                ),
              ),
              // Driver number + name on left
              Positioned(
                left: 20,
                bottom: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      number,
                      style: TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: theme.colorScheme.primary,
                        height: 0.9,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 106,
                      child: Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (team != null)
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: ImageResolver.teamImage(
                                team,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            team,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              // Position + Points on right
              Positioned(
                right: 20,
                bottom: 26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      position != null ? ordinalPosition(position) : '--',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Championship',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Position',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      points != null
                          ? '${formatStandingPoints(points)} pts'
                          : '-- pts',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Total Points',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ])));
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
        onTap: launcher
            ? null
            : () => showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                builder: (_) => const DriverPicker()),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.person_outline,
                  size: 64,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3)),
              const SizedBox(height: 16),
              Text('No Favorite Driver Selected',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                  launcher
                      ? 'Open GridLine to choose a driver'
                      : 'Tap to choose a driver',
                  style: theme.textTheme.bodySmall),
            ],
          ),
        ));
  }
}
