import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/utils/image_resolver.dart';

class FavoriteDriverCard extends StatelessWidget {
  const FavoriteDriverCard({super.key});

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

    final driver = driversProvider.getDriverById(favoriteDriverId);
    if (driver == null) {
      return _buildEmptyState(context);
    }

    // Try to get position and points from standings
    final standingIndex = standingsProvider.driverStandings
        .indexWhere((s) => s.driverId == favoriteDriverId);
    final standing = standingIndex >= 0
        ? standingsProvider.driverStandings[standingIndex]
        : null;
    final position = standing?.position;
    final team = standing?.constructorName ?? driver.constructorName;

    // Get points from standings if available, fallback to driver points
    double? points;
    if (standingIndex >= 0) {
      points = standingsProvider.driverStandings[standingIndex].points;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Container(
          height: 216,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Colors.black,
                Colors.black.withValues(alpha: 0.7),
                Colors.black.withValues(alpha: 0.3),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Driver portrait (full background, right-aligned)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: 0,
                child: Center(
                    child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white,
                      Colors.white,
                      Colors.transparent
                    ],
                    stops: [0, .24, .76, 1],
                  ).createShader(bounds),
                  child: ImageResolver.driverImage(driver.fullName,
                      width: 215, height: 216),
                )),
              ),
              // Fade gradient overlay on the left
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 200,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.black.withValues(alpha: 0.95),
                        Colors.black.withValues(alpha: 0.6),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              // Red bottom glow
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: 80,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        theme.colorScheme.primary.withValues(alpha: 0.15),
                      ],
                    ),
                  ),
                ),
              ),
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
                    const Text(
                      'SEE PROFILE',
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
              ),
              // Driver number + name on left
              Positioned(
                left: 20,
                bottom: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      driver.displayNumber,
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
                      width: 118,
                      child: Text(
                        driver.fullName,
                        style: const TextStyle(
                          fontSize: 22,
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
                bottom: 22,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      position != null ? 'P$position' : '--',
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
                      points != null ? '${points.round()} pts' : '-- pts',
                      style: const TextStyle(
                        fontSize: 28,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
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
          Text('Go to Settings to pick your favorite driver',
              style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
