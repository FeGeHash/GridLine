import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/theme/theme_data.dart';
import '../widgets/favorite_driver_card.dart';
import '../widgets/championship_card.dart';
import '../widgets/upcoming_race_card.dart';

class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'GRIDLINE',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<RacesProvider>().loadRaces();
          await context.read<StandingsProvider>().loadStandings();
          await context.read<DriversProvider>().loadDrivers();
        },
        color: theme.colorScheme.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FavoriteDriverCard(),
                const SizedBox(height: 16),
                const ChampionshipCard(),
                const SizedBox(height: 16),
                const UpcomingRaceCard(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
