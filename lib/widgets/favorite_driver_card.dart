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
      child: SizedBox(height: 206, child: Stack(children: [
        Positioned.fill(child: Align(alignment: Alignment.centerRight,
          child: ImageResolver.heroPortrait(favoriteDriverId, fullName))),
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
          colors: [const Color(0xff121315), const Color(0xff121315).withValues(alpha: .88), Colors.transparent],
          stops: const [0, .35, .76])))),
        Positioned.fill(child: Padding(padding: const EdgeInsets.all(15), child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
            const EditorialLabel('Featured driver'),
            const Spacer(),
            FractionallySizedBox(widthFactor: .63, alignment: Alignment.centerLeft, child: Text(
              fullName.toUpperCase(), maxLines: 3, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 25, height: 1.02, fontWeight: FontWeight.w900))),
            const SizedBox(height: 6),
            if (team != null) FractionallySizedBox(widthFactor: .63, alignment: Alignment.centerLeft, child: Text(
              team.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10, letterSpacing: 1.1, color: Colors.white70))),
            const Spacer(),
            Row(children: [
              Text(number, style: TextStyle(fontSize: 30, fontStyle: FontStyle.italic, fontWeight: FontWeight.w900, color: theme.colorScheme.primary)),
              const SizedBox(width: 9),
              Flexible(child: Text(position == null ? 'STANDINGS UNAVAILABLE' : 'P$position  •  ${points == null ? '—' : formatStandingPoints(points)} PTS',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
              const Spacer(),
              if (!launcher) IconButton(onPressed: () => showModalBottomSheet<void>(context: context, useSafeArea: true,
                isScrollControlled: true, builder: (_) => const DriverPicker()), icon: const Icon(Icons.arrow_forward_rounded), tooltip: 'Change favorite driver'),
            ]),
          ]))),
      ])),
    );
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
