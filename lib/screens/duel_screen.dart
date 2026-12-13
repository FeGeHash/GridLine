import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/api/jolpica_api.dart';
import '../core/models/standing.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/theme/dashboard.dart';
import 'paywall_screen.dart';

typedef Result = Map<String, dynamic>;
typedef Pair = ({Result left, Result right});
List<Pair> sharedRounds(List<Result> a, List<Result> b) {
  final right = {for (final row in b) row['round'].toString(): row};
  final rows = <Pair>[
    for (final r in a)
      if (right[r['round'].toString()] case final match?)
        (left: r, right: match)
  ];
  int round(Pair p) => int.tryParse(p.left['round'].toString()) ?? 0;
  return rows..sort((x, y) => round(y).compareTo(round(x)));
}

int finishOrder(Pair p) {
  final l = int.tryParse(p.left['position'].toString());
  final r = int.tryParse(p.right['position'].toString());
  if (l == null || r == null || l < 1 || r < 1) return 0;
  return l.compareTo(r);
}

class DuelScreen extends StatefulWidget {
  const DuelScreen({super.key, this.api});
  final JolpicaApi? api;
  @override
  State<DuelScreen> createState() => _DuelState();
}

class _DuelState extends State<DuelScreen> {
  String? left, right;
  bool recent = false;
  late final api = widget.api ?? JolpicaApi();
  final cache = <String, Future<List<Result>>>{};
  Future<List<List<Result>>>? request;
  (String, String)? pair;
  Future<List<Result>> fetch(String id) =>
      cache.putIfAbsent(id, () => api.getDriverSeasonResults(driverId: id));
  @override
  Widget build(BuildContext context) {
    if (!context.watch<ProProvider>().isPro) return const PaywallScreen();
    final data = context.watch<StandingsProvider>();
    final rows = data.driverStandings;
    final fav = context.watch<FavoritesProvider>().favoriteDriverId;
    final body = rows.length < 2
        ? Center(
            child: data.isLoading
                ? const CircularProgressIndicator()
                : TextButton(
                    onPressed: () => data.loadStandings(),
                    child: const Text('Standings unavailable • Retry')))
        : comparison(rows, fav);
    return Scaffold(
        appBar:
            AppBar(title: const FittedBox(child: Text('Head to head • PRO'))),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: body))));
  }

  Widget comparison(List<DriverStanding> rows, String? fav) {
    final a = rows.where((d) => d.driverId == (left ?? fav)).firstOrNull ??
        rows.first;
    final b = rows.where((d) => d.driverId == right && d != a).firstOrNull ??
        rows.firstWhere((d) => d != a);
    final ids = (a.driverId, b.driverId);
    if (pair != ids) {
      pair = ids;
      request = Future.wait([fetch(ids.$1), fetch(ids.$2)]);
    }
    Widget picker(DriverStanding d, bool first) {
      final color = constructorAccent(d.constructorId) ?? Colors.white;
      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: dashboardPanel(color),
          child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                  isExpanded: true,
                  value: d.driverId,
                  items: [
                    for (final option in rows)
                      if (option != (first ? b : a))
                        DropdownMenuItem(
                            value: option.driverId,
                            child: Text(option.driverName,
                                overflow: TextOverflow.ellipsis))
                  ],
                  onChanged: (v) => setState(() {
                        left = first ? v : a.driverId;
                        right = first ? b.driverId : v;
                      }))));
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('CURRENT SEASON',
          style: TextStyle(
              letterSpacing: 2, fontWeight: FontWeight.w800, fontSize: 12)),
      const SizedBox(height: 12),
      picker(a, true),
      const SizedBox(height: 8),
      picker(b, false),
      const SizedBox(height: 18),
      SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('All races')),
            ButtonSegment(value: true, label: Text('Last five'))
          ],
          selected: {recent},
          onSelectionChanged: (v) => setState(() => recent = v.first)),
      const SizedBox(height: 18),
      FutureBuilder(
          key: ValueKey(ids),
          future: request,
          builder: (context, snap) {
            if (!snap.hasData) return const LinearProgressIndicator();
            if (snap.data!.any((l) => l.isEmpty))
              return TextButton(
                  onPressed: () => setState(() {
                        cache.clear();
                        pair = null;
                      }),
                  child: const Text('Missing race results • Retry'));
            final common = sharedRounds(snap.data!.first, snap.data!.last);
            if (common.isEmpty) return const Text('No shared races yet.');
            final results = recent ? common.take(5).toList() : common;
            String label(DriverStanding d) =>
                d.driverCode ?? d.driverName.split(' ').last;
            final accent = Theme.of(context).colorScheme.primary;
            Widget stat(String title, String x, String y,
                {bool header = false}) {
              final style = TextStyle(
                  fontSize: header ? 16 : 14,
                  fontWeight: FontWeight.w800,
                  color: header ? accent : Colors.white);
              return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(children: [
                    Expanded(flex: 2, child: Text(x, style: style)),
                    Expanded(
                        flex: 5,
                        child: Text(title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 13))),
                    Expanded(
                        flex: 2,
                        child: Text(y, textAlign: TextAlign.end, style: style))
                  ]));
            }

            String points(bool first) =>
                formatStandingPoints(results.fold<double>(
                    0,
                    (sum, p) =>
                        sum +
                        (double.tryParse((first ? p.left : p.right)['points']
                                .toString()) ??
                            0)));
            String podiums(bool first) => results
                .where((p) {
                  final pos = int.tryParse(
                      (first ? p.left : p.right)['position'].toString());
                  return pos != null && pos > 0 && pos <= 3;
                })
                .length
                .toString();
            return Column(children: [
              Container(
                  padding: const EdgeInsets.all(16),
                  decoration: dashboardPanel(accent),
                  child: Column(children: [
                    stat('${results.length} shared GPs', label(a), label(b),
                        header: true),
                    const Divider(),
                    stat('Race points', points(true), points(false)),
                    stat('Podiums', podiums(true), podiums(false)),
                    stat(
                        'Finished ahead',
                        results
                            .where((p) => finishOrder(p) < 0)
                            .length
                            .toString(),
                        results
                            .where((p) => finishOrder(p) > 0)
                            .length
                            .toString())
                  ])),
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  child: Text(
                      'Grand Prix results only. Finished ahead counts races where both drivers have a numeric finish.',
                      style: TextStyle(color: Colors.white60, fontSize: 12))),
              for (final p in results) ...[
                stat(
                    p.left['raceName'].toString(),
                    p.left['position'].toString(),
                    p.right['position'].toString()),
                const Divider(height: 1)
              ]
            ]);
          })
    ]);
  }
}
