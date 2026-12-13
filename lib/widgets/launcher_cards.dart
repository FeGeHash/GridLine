import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/standing.dart';
import '../core/models/roster.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/theme/dashboard.dart';
import '../core/utils/image_resolver.dart';
import 'favorite_driver_card.dart';

// Temporary race-weekend fixture. Session times are local to Monaco.
const monacoSessions = [
  ('FRI  05', 'Practice 1', '13:30'),
  ('FRI  05', 'Practice 2', '17:00'),
  ('SAT  06', 'Practice 3', '12:30'),
  ('SAT  06', 'Qualifying', '16:00'),
  ('SUN  07', 'Race', '15:00'),
];

class MonacoWeekend extends StatelessWidget {
  const MonacoWeekend({super.key, this.sessions = false});
  final bool sessions;
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return RacingFrame(
        reverse: true,
        child: SizedBox(
            height: sessions ? 242 : 180,
            child: Stack(fit: StackFit.expand, children: [
              Image.asset('assets/images/monaco.webp', fit: BoxFit.cover),
              DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: sessions
                              ? Alignment.topCenter
                              : Alignment.centerLeft,
                          end: sessions
                              ? Alignment.bottomCenter
                              : Alignment.centerRight,
                          colors: sessions
                              ? const [Color(0xbb07080c), Color(0xfe06070a)]
                              : const [
                                  Color(0xfe06070b),
                                  Color(0xcf06070b),
                                  Color(0x3306070b)
                                ]))),
              Padding(
                  padding: const EdgeInsets.fromLTRB(17, 14, 17, 12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(sessions ? Icons.schedule : Icons.sports_score,
                              size: 20, color: color),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(
                                  sessions ? 'ALL SESSIONS' : 'UPCOMING RACE',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      letterSpacing: 1))),
                          const Text('MONACO   /   DEMO',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold)),
                        ]),
                        if (sessions) ...[
                          const SizedBox(height: 8),
                          const Text('5–7 June 2026   ·   Local time',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 8),
                          for (final item in monacoSessions)
                            Expanded(
                                child: DecoratedBox(
                                    decoration: BoxDecoration(
                                        border: const Border(
                                            top: BorderSide(
                                                color: Colors.white12)),
                                        color: item.$2 == 'Race'
                                            ? color.withValues(alpha: .21)
                                            : null),
                                    child: Row(children: [
                                      SizedBox(
                                          width: 68,
                                          child: Text(item.$1,
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.white70))),
                                      Expanded(
                                          child: Text(item.$2,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w600))),
                                      Text(item.$3,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16)),
                                    ]))),
                        ] else ...[
                          const Spacer(),
                          const Text('Monaco Grand Prix',
                              style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 24,
                                  letterSpacing: -.8)),
                          const Text('Circuit de Monaco',
                              style: TextStyle(
                                  fontSize: 13, color: Colors.white70)),
                          const Spacer(),
                          Row(children: [
                            Container(width: 3, height: 18, color: color),
                            const SizedBox(width: 9),
                            const Flexible(
                                child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('SUN  07 JUN     15:00 CEST',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                            letterSpacing: .6))))
                          ])
                        ]
                      ]))
            ])));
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
                              accent.withValues(alpha: .46),
                              accent.withValues(alpha: .09)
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
