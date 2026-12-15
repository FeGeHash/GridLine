import '../core/utils/image_resolver.dart';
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
    final ca = constructorAccent(a.constructorId) ?? Colors.white70;
    final cb = constructorAccent(b.constructorId) ?? Colors.white70;
    Widget side(DriverStanding d, bool first) {
      final color = first ? ca : cb;
      final other = first ? b : a;
      return Expanded(
          child: Column(children: [
        Expanded(
            child: ClipRect(
                child: Stack(fit: StackFit.expand, children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: Alignment(first ? -.5 : .5, 0),
                      radius: 1.04,
                      colors: [
                color.withValues(alpha: .88),
                color.withValues(alpha: .24),
                Colors.black
              ]))),
          if (d.driverNumber != null)
            Positioned(
                top: -6,
                left: first ? 6 : null,
                right: first ? null : 6,
                child: Text(d.driverNumber!,
                    style: TextStyle(
                        fontSize: 62,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        color: Colors.white.withValues(alpha: .23)))),
          Positioned.fill(
            top: 14,
            child: AnimatedSwitcher(
              duration: Duration(
                  milliseconds:
                      MediaQuery.disableAnimationsOf(context) ? 0 : 240),
              child: DuelPortrait(
                  key: ValueKey(d.driverId), driver: d, onLeft: first),
            ),
          ),
          const DecoratedBox(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xff0a0a0f)],
                      stops: [.61, 1]))),
        ]))),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                    isExpanded: true,
                    icon: const Icon(Icons.expand_more, size: 17),
                    value: d.driverId,
                    selectedItemBuilder: (_) => [
                          for (final option in rows)
                            if (option != other)
                              Center(
                                  child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                          option.driverName
                                              .split(' ')
                                              .last
                                              .toUpperCase(),
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontStyle: FontStyle.italic,
                                              fontWeight: FontWeight.w900))))
                        ],
                    items: [
                      for (final option in rows)
                        if (option != other)
                          DropdownMenuItem(
                              value: option.driverId,
                              child: Text(option.driverName,
                                  overflow: TextOverflow.ellipsis))
                    ],
                    onChanged: (v) => setState(() {
                          left = first ? v : a.driverId;
                          right = first ? b.driverId : v;
                        })))),
        Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
            child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(d.constructorName.toUpperCase(),
                    style: TextStyle(
                        color: Color.lerp(color, Colors.white, .28),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.7)))),
        Container(height: 3, color: color)
      ]));
    }

    return ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
        children: [
          Container(
              height: MediaQuery.sizeOf(context).width.clamp(320, 480) * .63,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  color: const Color(0xff0a0a0f),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    for (final first in [true, false])
                      BoxShadow(
                          color: (first ? ca : cb).withValues(alpha: .16),
                          blurRadius: 18,
                          offset: Offset(first ? -6 : 6, 0))
                  ]),
              child: Stack(children: [
                Row(children: [side(a, true), side(b, false)]),
                Align(
                    alignment: const Alignment(0, .15),
                    child: Tooltip(
                        message: 'Swap drivers',
                        child: Semantics(
                            button: true,
                            child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => setState(() {
                                      left = b.driverId;
                                      right = a.driverId;
                                    }),
                                child: SizedBox.square(
                                    dimension: 54,
                                    child: Center(
                                        child: Transform.rotate(
                                            angle: -.1,
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6),
                                                decoration: BoxDecoration(
                                                    color: Colors.black,
                                                    border: Border.all(
                                                        color: Colors.white30),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: const Text('VS',
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        fontSize: 17,
                                                        fontStyle: FontStyle
                                                            .italic)))))))))),
              ])),
          const SizedBox(height: 16),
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

                Widget stat(String title, String x, String y,
                    {bool header = false, bool race = false}) {
                  final l = double.tryParse(x), r = double.tryParse(y);
                  final fraction =
                      l == null || r == null || l + r == 0 ? .5 : l / (l + r);
                  final metric = !header && l != null && r != null && !race;
                  Widget value(String value, Color color, bool first) =>
                      Expanded(
                          flex: 2,
                          child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: first
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Text(value,
                                  style: TextStyle(
                                      fontSize: metric ? 21 : 15,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                      color: header
                                          ? Color.lerp(color, Colors.white, .25)
                                          : Colors.white))));
                  return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      child: Column(children: [
                        Row(children: [
                          value(x, ca, true),
                          Expanded(
                              flex: 5,
                              child: Text(title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600))),
                          value(y, cb, false)
                        ]),
                        if (metric) ...[
                          const SizedBox(height: 7),
                          TweenAnimationBuilder<double>(
                              duration: Duration(
                                  milliseconds:
                                      MediaQuery.disableAnimationsOf(context)
                                          ? 0
                                          : 380),
                              curve: Curves.easeOutCubic,
                              tween: Tween(begin: .5, end: fraction),
                              builder: (_, v, child) => ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: Row(children: [
                                    if (v > 0)
                                      Expanded(
                                          flex: (v * 10000)
                                              .round()
                                              .clamp(1, 10000),
                                          child:
                                              Container(height: 5, color: ca)),
                                    const SizedBox(width: 3),
                                    if (v < 1)
                                      Expanded(
                                          flex: ((1 - v) * 10000)
                                              .round()
                                              .clamp(1, 10000),
                                          child:
                                              Container(height: 5, color: cb))
                                  ])))
                        ]
                      ]));
                }

                String points(bool first) =>
                    formatStandingPoints(results.fold<double>(
                        0,
                        (sum, p) =>
                            sum +
                            (double.tryParse(
                                    (first ? p.left : p.right)['points']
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
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white12),
                          gradient: LinearGradient(colors: [
                            Color.alphaBlend(
                                ca.withValues(alpha: .12), Colors.black),
                            const Color(0xff101116),
                            Color.alphaBlend(
                                cb.withValues(alpha: .12), Colors.black)
                          ])),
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
                          style:
                              TextStyle(color: Colors.white60, fontSize: 12))),
                  for (final p in results) ...[
                    stat(
                        p.left['raceName'].toString(),
                        p.left['position'].toString(),
                        p.right['position'].toString(),
                        race: true),
                    const Divider(height: 1)
                  ]
                ]);
              })
        ]);
  }
}

/// Each slot has a separately rendered pose, keeping the suit artwork upright.
class DuelPortrait extends StatelessWidget {
  const DuelPortrait({super.key, required this.driver, required this.onLeft});
  final DriverStanding driver;
  final bool onLeft;

  static const roster = {
    'antonelli',
    'verstappen',
    'russell',
    'norris',
    'hamilton',
    'leclerc',
    'piastri',
    'hadjar',
    'lawson',
    'gasly',
    'lindblad',
    'colapinto',
    'bearman',
    'bortoleto',
    'hulkenberg',
    'sainz',
    'ocon',
    'alonso',
    'albon',
    'tsunoda',
    'hirakawa',
    'stroll',
    'bottas',
    'perez',
    'camara',
  };

  static String? asset(String driverId, {required bool onLeft}) {
    final key = driverId.toLowerCase().split('_').last;
    if (!roster.contains(key)) return null;
    return 'assets/images/duels/${key}_${onLeft ? "left" : "right"}.webp';
  }

  @override
  Widget build(BuildContext context) {
    final path = asset(driver.driverId, onLeft: onLeft);
    Widget fallback() => FittedBox(
        fit: BoxFit.contain,
        child: ImageResolver.heroPortrait(driver.driverId, driver.driverName));
    if (path == null) return fallback();
    return Image.asset(path,
        semanticLabel: driver.driverName,
        alignment: Alignment.bottomCenter,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => fallback());
  }
}
