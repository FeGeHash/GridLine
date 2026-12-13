import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api/jolpica_api.dart';
import '../core/models/standing.dart';
import '../core/providers/pro_provider.dart';
import 'paywall_screen.dart';

class SeasonLink extends StatelessWidget {
  const SeasonLink({super.key});
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          leading: const Icon(Icons.history),
          title: const Text('Historical seasons'),
          subtitle: const Text('Compare years and explore race results'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SeasonArchive()))));
}

typedef Rank = ({
  String id,
  String name,
  String team,
  int position,
  int wins,
  double points
});

class SeasonArchive extends StatefulWidget {
  const SeasonArchive({super.key});
  @override
  State<SeasonArchive> createState() => _ArchiveState();
}

class _ArchiveState extends State<SeasonArchive> {
  final api = JolpicaApi();
  int year = DateTime.now().year - 1;
  int? compare;
  bool teams = false;
  final cache = <(int, bool), Future<List<Rank>>>{};
  Future<List<Rank>> load(int y, bool team) =>
      cache.putIfAbsent((y, team), () async {
        if (team) {
          final list = await api.getConstructorStandings(season: '$y');
          return [
            for (final d in list)
              (
                id: d.constructorId,
                name: d.constructorName,
                team: '',
                position: d.position,
                wins: d.wins,
                points: d.points
              )
          ];
        }
        final list = await api.getDriverStandings(season: '$y');
        return [
          for (final d in list)
            (
              id: d.driverId,
              name: d.driverName,
              team: d.teamName,
              position: d.position,
              wins: d.wins,
              points: d.points
            )
        ];
      });
  Widget picker(bool second) => DropdownButton<int>(
      isExpanded: true,
      value: second ? compare : year,
      hint: const Text('Compare'),
      items: [
        if (second)
          const DropdownMenuItem(value: null, child: Text('No comparison')),
        for (int y = DateTime.now().year - 1; y >= (teams ? 1958 : 1950); y--)
          if (!second || y != year)
            DropdownMenuItem(value: y, child: Text('$y'))
      ],
      onChanged: (v) => setState(() {
            if (second) {
              compare = v;
            } else {
              year = v!;
              if (compare == year) compare = null;
            }
          }));
  void detail(Rank d) {
    final season = '$year';
    showModalBottomSheet(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        builder: (_) => FutureBuilder(
            future: api.getDriverSeasonResults(driverId: d.id, season: season),
            builder: (context, snap) {
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());
              return ListView(
                  padding: const EdgeInsets.only(bottom: 36),
                  children: [
                    ListTile(
                        title: Text(d.name),
                        subtitle: Text('$season   /   Grid → Finish')),
                    if (snap.data!.isEmpty)
                      const ListTile(
                          title: Text(
                              'No results available. Check your connection.')),
                    for (final r in snap.data!)
                      ListTile(
                          title: Text(r['raceName']),
                          subtitle: Text("${r['points']} pts"),
                          trailing: Text("${r['grid']} → ${r['position']}"))
                  ]);
            }));
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<ProProvider>().isPro) return const PaywallScreen();
    return Scaffold(
        appBar: AppBar(title: const Text('Historical seasons')),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Drivers')),
                ButtonSegment(value: true, label: Text('Teams'))
              ],
              selected: {
                teams
              },
              onSelectionChanged: (v) => setState(() {
                    teams = v.first;
                    if (teams && year < 1958) year = 1958;
                    if (teams && ((compare ?? 1958) < 1958 || compare == year))
                      compare = null;
                  })),
          Row(children: [
            Expanded(child: picker(false)),
            const SizedBox(width: 24),
            Expanded(child: picker(true))
          ]),
          if (!teams) const Text('Tap a driver for race results.'),
          if (compare != null)
            Text('Second line shows $compare for each matching entry.'),
          FutureBuilder(
              key: ValueKey((year, compare, teams)),
              future: Future.wait([
                load(year, teams),
                if (compare != null) load(compare!, teams)
              ]),
              builder: (context, snap) {
                if (!snap.hasData) return const LinearProgressIndicator();
                final rows = snap.data!.first;
                final others = {
                  if (compare != null)
                    for (final r in snap.data!.last) r.id: r
                };
                return Column(children: [
                  if (snap.data!.any((l) => l.isEmpty))
                    TextButton.icon(
                        onPressed: () => setState(cache.clear),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Incomplete season data • Retry')),
                  for (final d in rows)
                    Card(
                        child: ListTile(
                            onTap: teams ? null : () => detail(d),
                            leading: Text('${d.position}',
                                style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w900)),
                            title: Text(d.name),
                            subtitle: Text([
                              if (d.team.isNotEmpty) d.team,
                              '${d.wins} wins',
                              if (compare != null)
                                if (others[d.id] case final r?)
                                  '$compare • P${r.position} • ${formatStandingPoints(r.points)} pts'
                                else
                                  '$compare • —'
                            ].join('  ')),
                            trailing:
                                Text('${formatStandingPoints(d.points)} pts')))
                ]);
              })
        ])));
  }
}
