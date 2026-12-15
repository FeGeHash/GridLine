import 'package:intl/intl.dart';
import '../core/models/race.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api/jolpica_api.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/models/standing.dart';
import 'paywall_screen.dart';

const pitChannel = MethodChannel('com.gridline.app/pit');

class PitWall extends StatefulWidget {
  const PitWall({super.key, this.inTour = false, this.predictions = false});
  final bool inTour, predictions;
  @override
  State<PitWall> createState() => _PitWallState();
}

class _PitWallState extends State<PitWall> {
  static const tools = [
    'Strategy Lab',
    'Championship',
    'Predictions',
    'Driver DNA'
  ];
  late int tab = widget.predictions ? 2 : 0;
  int laps = 57, stop = 27;
  double loss = 22, wear = .08, base = 90;
  bool sprint = false, busy = false;
  final order = <String>[], picks = <String>[], duel = <String>[];
  String? raceId;
  List<String> output = [];
  late final api = JolpicaApi();
  void edit(VoidCallback fn) => setState(() {
        fn();
        output = [];
      });

  Future<void> run(Future<List<String>> Function() action) async {
    setState(() {
      busy = true;
      output = [];
    });
    try {
      final lines = await action();
      if (mounted) setState(() => output = lines);
    } catch (_) {
      if (mounted)
        setState(() => output = [
              'Could not load results. Check your connection and try again.'
            ]);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget slider(String title, double value, double low, double high, int steps,
          ValueChanged<double> change) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title),
        Slider(
            value: value,
            min: low,
            max: high,
            divisions: steps,
            onChanged: (v) => edit(() => change(v)))
      ]);
  List<Widget> strategy() => [
        const Text(
            'Compare one stop against two evenly spaced stops. Each fresh set resets lap time. This model assumes linear tyre wear and clear air.'),
        const SizedBox(height: 18),
        slider('Distance   •   $laps laps', laps.toDouble(), 6, 100, 94, (n) {
          laps = n.round();
          stop = min(stop, laps - 1);
        }),
        slider('Plan A   •   pit after lap $stop', stop.toDouble(), 1,
            laps - 1.0, laps - 2, (n) => stop = n.round()),
        slider('Fresh tyres   •   ${base.toStringAsFixed(1)} s', base, 60, 130,
            140, (v) => base = v),
        slider('Wear   •   +${wear.toStringAsFixed(2)} s per lap', wear, 0, .4,
            40, (v) => wear = v),
        slider('Pit loss   •   ${loss.round()} s', loss, 0, 45, 45,
            (v) => loss = v),
        FilledButton(
            onPressed: () => run(() async {
                  final third = laps ~/ 3, second = (2 * laps) ~/ 3;
                  List<num> stint(int n) => [n, base, wear];
                  final times =
                      (await pitChannel.invokeListMethod<double>('strategy', {
                    'a': [stint(stop), stint(laps - stop)],
                    'b': [
                      stint(third),
                      stint(second - third),
                      stint(laps - second)
                    ],
                    'loss': loss
                  }))!;
                  final gap = times.last;
                  return [
                    gap.abs() < .005
                        ? 'Equal times'
                        : 'Plan ${gap > 0 ? "A" : "B"} faster by ${gap.abs().toStringAsFixed(2)} s',
                    'A   •   Lap $stop   ·   ${times.first.toStringAsFixed(2)} s',
                    'B   •   Laps $third & $second   ·   ${times[1].toStringAsFixed(2)} s'
                  ];
                }),
            child: const Text('Compare strategies'))
      ];

  Widget picker(
      List<DriverStanding> grid, List<String> ids, int i, String label,
      {int start = 0}) {
    return Row(children: [
      SizedBox(width: 52, child: Text(label)),
      Expanded(
          child: DropdownButton<String>(
              isExpanded: true,
              value: ids[i],
              items: [
                for (final d in grid)
                  DropdownMenuItem(
                      value: d.driverId,
                      child:
                          Text(d.driverName, overflow: TextOverflow.ellipsis))
              ],
              onChanged: (id) => edit(() {
                    if (id == null) return;
                    final other = ids.indexOf(id, start);
                    if (i >= start && other >= start) ids[other] = ids[i];
                    ids[i] = id;
                  })))
    ]);
  }

  List<Widget> drivers(List<DriverStanding> grid) {
    if (grid.length < 3)
      return [
        TextButton(
            onPressed: () => context.read<StandingsProvider>().loadStandings(),
            child: const Text('Reload standings'))
      ];
    final names = {for (final d in grid) d.driverId: d.driverName};
    void ensure(List<String> ids, int count) {
      if (ids.length != count || !ids.every(names.containsKey)) {
        ids
          ..clear()
          ..addAll(names.keys.take(count));
      }
    }

    ensure(order, min(10, grid.length));
    ensure(duel, 2);
    if (tab == 1) {
      final count = min(order.length, sprint ? 8 : 10);
      return [
        const Text(
            'Set the scoring order for one extra round. Selecting an existing pick swaps positions. Ties use driver ID, without countback or penalties.'),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Sprint points'),
            value: sprint,
            onChanged: (v) => edit(() => sprint = v)),
        for (int i = 0; i < count; i++) picker(grid, order, i, 'P${i + 1}'),
        FilledButton(
            onPressed: () => run(() async {
                  final totals = (await pitChannel
                      .invokeMapMethod<String, int>('simulate', {
                    'order': order.take(count).toList(),
                    'sprint': sprint,
                    'points': {
                      for (final d in grid) d.driverId: d.points.toInt()
                    }
                  }))!;
                  final ranked = grid.toList();
                  double total(DriverStanding d) =>
                      totals[d.driverId]! + (d.points % 1);
                  ranked.sort((a, b) {
                    final diff = total(b).compareTo(total(a));
                    return diff != 0 ? diff : a.driverId.compareTo(b.driverId);
                  });
                  return [
                    'Projected standings',
                    for (final (i, d) in ranked.indexed)
                      '${i + 1}   ${d.driverName}   ·   ${formatStandingPoints(total(d))} pts'
                  ];
                }),
            child: const Text('Simulate round'))
      ];
    }
    if (tab == 2) {
      final calendar = context.watch<RacesProvider>();
      if (calendar.races.isEmpty)
        return [
          TextButton(
              onPressed: () => calendar.loadRaces(),
              child: const Text('Reload race calendar'))
        ];
      String key(Race r) => 'picks.${r.season}.${r.round}';
      final race = calendar.races.where((r) => key(r) == raceId).firstOrNull ??
          calendar.nextRace ??
          calendar.races.first;
      final rewards = context.watch<ProProvider>().rewards;
      final savedPicks = rewards.saved(race);
      final earned = rewards.awarded(race);
      final open = rewards.open(race);
      if (raceId != key(race)) {
        raceId = key(race);
        picks.clear();
      }
      if (picks.isEmpty &&
          savedPicks != null &&
          savedPicks.every(names.containsKey)) {
        picks.addAll(savedPicks);
      }
      if (picks.length != 4 || !picks.every(names.containsKey)) {
        picks
          ..clear()
          ..add(names.keys.first)
          ..addAll(names.keys.take(3));
      }
      return [
        const Text(
            'Earn 30 points for pole, 30 per exact podium place and 10 for a podium pick in the wrong place.'),
        const SizedBox(height: 8),
        Text(
            earned != null
                ? 'Scored  •  +$earned points'
                : open
                    ? 'Picks lock ${DateFormat.MMMd().add_jm().format(race.qualifyingDateTime!.toLocal())} local time.'
                    : savedPicks == null
                        ? 'Entries closed. Practice picks earn no points.'
                        : 'Entry locked. Score once race results are available.',
            style: Theme.of(context).textTheme.titleSmall),
        if (savedPicks != null)
          Text(
              'Saved • ${savedPicks.map((id) => names[id] ?? id).join(" / ")}'),
        DropdownButton<String>(
            isExpanded: true,
            value: key(race),
            items: [
              for (final r in calendar.races)
                DropdownMenuItem(value: key(r), child: Text(r.raceName))
            ],
            onChanged: (v) => edit(() {
                  raceId = v;
                  picks.clear();
                })),
        for (int i = 0; i < 4; i++)
          picker(grid, picks, i, i == 0 ? 'Pole' : 'P$i', start: 1),
        if (!open && savedPicks == null)
          FilledButton(
              onPressed: () => run(() async {
                    final prefs = await SharedPreferences.getInstance();
                    if (!await prefs.setStringList(key(race), picks))
                      return ['Save failed'];
                    return [
                      'Practice picks saved. This round is closed for points.'
                    ];
                  }),
              child: const Text('Save picks'))
        else if (open)
          FilledButton(
              onPressed: !rewards.ready
                  ? null
                  : () => run(() async {
                        try {
                          if (!await rewards.save(race, picks))
                            return ['Entries closed or invalid picks.'];
                          return ['Saved for ${race.raceName}'];
                        } catch (_) {
                          return ['Could not save your picks. Try again.'];
                        }
                      }),
              child: const Text('Save picks')),
        TextButton(
            onPressed: () => run(() async {
                  final saved = savedPicks ??
                      (await SharedPreferences.getInstance())
                          .getStringList(key(race));
                  if (saved == null ||
                      saved.length != 4 ||
                      !saved.every(names.containsKey))
                    return ['No matching picks saved for this round.'];
                  picks
                    ..clear()
                    ..addAll(saved);
                  return ['Picks restored'];
                }),
            child: const Text('Load saved picks')),
        OutlinedButton(
            onPressed: () => run(() async {
                  final q = await api.classification(race, 'qualifying');
                  final r = await api.classification(race, 'results');
                  if (q.isEmpty || r.length < 3)
                    return ['Qualifying and race results are both required.'];
                  final actual = [
                    for (final entry in [q.first, ...r.take(3)])
                      entry['Driver']['driverId'] as String
                  ];
                  Future<int> score(List<String> entry) async =>
                      (await pitChannel.invokeMethod<int>(
                          'score', {'picks': entry, 'actual': actual}))!;
                  final awarded = await rewards.settle(race, score);
                  final points = await score(picks);
                  return [
                    if (awarded != null) 'Saved picks  •  +$awarded points',
                    'Current picks  •  $points / 12',
                    'Pole   ·   ${names[actual.first] ?? actual.first}',
                    for (int i = 1; i < 4; i++)
                      'P$i   ·   ${names[actual[i]] ?? actual[i]}'
                  ];
                }),
            child: Text(savedPicks != null && earned == null
                ? 'Score saved picks & claim points'
                : 'Score practice picks'))
      ];
    }
    if (!context.watch<ProProvider>().isPro)
      return [
        const Text(
            'Compare classified finishes, consistency and positions gained across the season.'),
        FilledButton(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PaywallScreen())),
            child: const Text('Unlock Driver DNA • PRO'))
      ];
    return [
      const Text(
          'Season results   •   Only rounds with two classified finishes count toward the rivalry.'),
      for (int i = 0; i < 2; i++) picker(grid, duel, i, i == 0 ? 'A' : 'B'),
      FilledButton(
          onPressed: () => run(() async {
                Future<Map<String, List<num?>>> rows(String id) async {
                  final data = await api.getDriverSeasonResults(driverId: id);
                  return {
                    for (final row in data)
                      row['round'].toString(): [
                        int.tryParse('${row["grid"]}'),
                        int.tryParse('${row["position"]}'),
                        double.tryParse('${row["points"]}') ?? 0.0
                      ]
                  };
                }

                final a = await rows(duel.first), b = await rows(duel.last);
                if (a.isEmpty || b.isEmpty)
                  return [
                    'Season results unavailable for one or both drivers. Try another pairing.'
                  ];
                final result = (await pitChannel
                    .invokeListMethod<List>('dna', {'a': a, 'b': b}))!;
                String show(dynamic x) => x == null
                    ? '—'
                    : x is double
                        ? x.toStringAsFixed(2)
                        : x.toString();
                const labels = [
                  'Classified',
                  'Wins',
                  'Podiums',
                  'Mean finish',
                  'Finish deviation',
                  'Mean places gained',
                  'Race points'
                ];
                return [
                  'Rivalry   •   ${result[2][0]} – ${result[2][1]}   ·   ${result[2][2]} tied',
                  for (int i = 0; i < 2; i++) ...[
                    '${names[duel[i]]}',
                    for (int j = 0; j < labels.length; j++)
                      '${labels[j]}   ·   ${show(result[i][j])}'
                  ]
                ];
              }),
          child: const Text('Compare season'))
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: !widget.inTour,
            title: const Text('Pit Wall')),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: AbsorbPointer(
                        absorbing: busy,
                        child: ListView(
                            padding: const EdgeInsets.all(18),
                            children: [
                              Wrap(spacing: 8, children: [
                                for (final (i, name) in tools
                                    .take(widget.inTour ? 3 : tools.length)
                                    .indexed)
                                  ChoiceChip(
                                      label: Text(name),
                                      selected: tab == i,
                                      onSelected: (_) => edit(() => tab = i))
                              ]),
                              const SizedBox(height: 18),
                              Text(tools[tab],
                                  style: theme.textTheme.headlineSmall),
                              const SizedBox(height: 10),
                              if (tab == 0)
                                ...strategy()
                              else
                                ...drivers(context
                                    .watch<StandingsProvider>()
                                    .driverStandings),
                              if (busy) const LinearProgressIndicator(),
                              if (output.isNotEmpty)
                                Card(
                                    child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              for (final (i, line)
                                                  in output.indexed)
                                                Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(vertical: 4),
                                                    child: Text(line,
                                                        style: i == 0 ||
                                                                tab == 3 &&
                                                                    (i == 1 ||
                                                                        i == 9)
                                                            ? theme.textTheme
                                                                .titleMedium
                                                                ?.copyWith(
                                                                    color: theme
                                                                        .colorScheme
                                                                        .primary)
                                                            : null))
                                            ]))),
                              const SizedBox(height: 60)
                            ]))))));
  }
}
