import 'package:intl/intl.dart';
import '../core/providers/races_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/standing.dart';
import '../core/models/roster.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/theme/dashboard.dart';
import '../core/utils/image_resolver.dart';
import 'favorite_driver_card.dart';

class MonacoWeekend extends StatelessWidget {
  const MonacoWeekend({super.key, this.sessions = false});
  final bool sessions;
  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<RacesProvider>();
    final race = schedule.upcomingRaces.firstOrNull;
    final color = Theme.of(context).colorScheme.primary;
    final events = [
      ('Practice 1', race?.firstPracticeDateTime),
      ('Practice 2', race?.secondPracticeDateTime),
      ('Practice 3', race?.thirdPracticeDateTime),
      ('Sprint qualifying', race?.shootoutDateTime),
      ('Sprint', race?.sprintDateTime),
      ('Qualifying', race?.qualifyingDateTime),
      ('Race', race?.raceDateTime)
    ].where((e) => e.$2 != null).toList()
      ..sort((a, b) => a.$2!.compareTo(b.$2!));
    return RacingFrame(
        reverse: true,
        child: SizedBox(
            height: sessions ? 242 : 180,
            child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xff202123), Color(0xff141517)])),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(sessions ? Icons.schedule : Icons.sports_score,
                            color: color, size: 18),
                        const SizedBox(width: 8),
                        Text(
                            sessions ? 'RACE WEEKEND / LOCAL' : 'NEXT RACE',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 12)),
                        const Spacer(),
                        if (race != null) Text('R${race.round}')
                      ]),
                      if (race == null)
                        Expanded(
                            child: Center(
                                child: Text(schedule.isLoading
                                    ? 'Loading schedule…'
                                    : schedule.races.isEmpty
                                        ? 'Race calendar unavailable'
                                        : 'Season complete • No upcoming race')))
                      else ...[
                        if (!sessions) const Spacer(),
                        Text(race.raceName.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: sessions ? 17 : 23,
                                fontWeight: FontWeight.w900)),
                        if (sessions) ...[
                          for (final event in events)
                            Expanded(
                                child: Row(children: [
                              Expanded(
                                  child: Text(event.$1,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis)),
                              Text(
                                  DateFormat('EEE dd   HH:mm')
                                      .format(event.$2!.toLocal()),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))
                            ]))
                        ] else ...[
                          Text(race.circuit.circuitName,
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          const Spacer(),
                          Text(
                              race.time == null || race.raceDateTime == null
                                  ? race.date
                                  : DateFormat('EEE dd MMM   HH:mm').format(
                                          race.raceDateTime!.toLocal()) +
                                      ' local',
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.bold))
                        ]
                      ]
                    ]))));
  }
}

class LauncherStandings extends StatelessWidget {
  const LauncherStandings({super.key});
  @override
  Widget build(BuildContext context) {
    final all = context.watch<StandingsProvider>().driverStandings;
    final id = context.watch<FavoritesProvider>().favoriteDriverId;
    final favorite = all.where((d) => d.driverId == id).firstOrNull;
    final extra = rosterDriver(id ?? '');
    final accent = Theme.of(context).colorScheme.primary;
    return RacingFrame(
        child: SizedBox(
            height: 256,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(children: [
                  Row(children: [
                    Icon(Icons.sports_score, color: accent),
                    const SizedBox(width: 8),
                    const Expanded(
                        child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: Text('DRIVER STANDINGS',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: .6)))),
                    const Text('PTS',
                        style: TextStyle(color: Colors.white60, fontSize: 11))
                  ]),
                  const SizedBox(height: 5),
                  for (final d in all.take(5)) Expanded(child: _row(d)),
                  if (id != null)
                    Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: LinearGradient(colors: [
                              accent.withValues(alpha: .20),
                              accent.withValues(alpha: .06)
                            ])),
                        child: favorite != null
                            ? _row(favorite, star: true)
                            : Row(children: [
                                const Icon(Icons.star, size: 16),
                                const SizedBox(width: 6),
                                Text(extra?.fullName ?? 'Favorite driver'),
                                const Spacer(),
                                const Text('—')
                              ]))
                ]))));
  }

  Widget _row(DriverStanding d, {bool star = false}) => Row(children: [
        SizedBox(
            width: 26,
            child: Text('${d.position}',
                style: const TextStyle(fontWeight: FontWeight.bold))),
        Container(
            height: 20,
            width: 3,
            color: constructorAccent(d.constructorId) ?? Colors.white54),
        const SizedBox(width: 8),
        ImageResolver.teamImage(d.teamName, width: 25, height: 21),
        const SizedBox(width: 10),
        Expanded(
            child: Text(d.driverName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600))),
        if (star)
          const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Icon(Icons.star, size: 16)),
        Text(formatStandingPoints(d.points),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ]);
}

const launcherPresets = <String, Widget>{
  'driver': FavoriteDriverCard(launcher: true),
  'race': MonacoWeekend(),
  'sessions': MonacoWeekend(sessions: true),
  'standings': LauncherStandings(),
};
