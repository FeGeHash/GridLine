import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/models/f2_season.dart';
import '../core/models/roster.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/f2_standings.dart';
import '../core/theme/dashboard.dart';
import '../core/utils/image_resolver.dart';

class SeriesSwitch extends StatelessWidget implements PreferredSizeWidget {
  const SeriesSwitch(this.f2, this.change, {super.key});
  final bool f2;
  final ValueChanged<bool> change;
  @override
  Size get preferredSize => const Size.fromHeight(54);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 7),
      child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          child: Row(children: [
            for (final v in [false, true])
              Expanded(
                  child: Padding(
                      padding: const EdgeInsets.all(3),
                      child: Material(
                          color: v == f2
                              ? Theme.of(context).colorScheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(11),
                          child: InkWell(
                              borderRadius: BorderRadius.circular(11),
                              onTap: () => change(v),
                              child: SizedBox(
                                  height: 38,
                                  child: Center(
                                      child: Text(v ? 'F2' : 'F1',
                                          style: TextStyle(
                                              fontFamily: 'Montserrat',
                                              fontWeight: FontWeight.w900,
                                              color: v == f2
                                                  ? Theme.of(context)
                                                      .colorScheme
                                                      .onPrimary
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .onSurface))))))))
          ])));
}

class F2Table extends StatelessWidget {
  const F2Table({required this.teams, super.key});
  final bool teams;
  @override
  Widget build(BuildContext context) {
    final data = context.watch<StandingsProvider>();
    final rows = teams ? data.teamsF2 : data.driversF2;
    final stamp = data.checked == null
        ? 'Bundled results'
        : DateFormat('d MMM, HH:mm').format(data.checked!);
    return RefreshIndicator(
        onRefresh: data.refreshF2,
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 110),
            children: [
              Row(children: [
                Expanded(
                    child: Text('F2   /   2026',
                        style: Theme.of(context).textTheme.titleMedium)),
                Text(
                    data.updating
                        ? 'Updating…'
                        : '${data.offline ? "Cached · " : ""}$stamp',
                    style: Theme.of(context).textTheme.bodySmall),
                IconButton(
                    tooltip: 'Refresh F2',
                    onPressed: data.updating ? null : data.refreshF2,
                    icon: const Icon(Icons.sync, size: 19))
              ]),
              for (final (index, entry) in rows.entries.indexed)
                Builder(builder: (context) {
                  final id = teams ? null : f2Ids[entry.key];
                  final d = f2Roster[id];
                  final team = teams ? entry.key : d?.$3;
                  final color = constructorAccent(team) ??
                      Theme.of(context).colorScheme.primary;
                  return Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: raceSurface(context),
                      child: Row(children: [
                        SizedBox(
                            width: 31,
                            child: Text('${index + 1}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17))),
                        Container(width: 3, height: 33, color: color),
                        const SizedBox(width: 10),
                        if (id != null) ...[
                          ClipOval(
                              child: SizedBox.square(
                                  dimension: 38,
                                  child: ImageResolver.heroPortrait(
                                      id, entry.key))),
                          const SizedBox(width: 8)
                        ],
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(d == null ? entry.key : '${d.$1} ${d.$2}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              if (d != null)
                                Text(d.$3,
                                    style:
                                        Theme.of(context).textTheme.bodySmall)
                            ])),
                        Text('${entry.value} pts',
                            style: const TextStyle(fontWeight: FontWeight.w800))
                      ]));
                })
            ]));
  }
}

class F2Calendar extends StatelessWidget {
  const F2Calendar({super.key});
  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 110), children: [
        Text('FORMULA 2    /    2026',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 14),
        for (final (i, r) in weekends.indexed)
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: raceSurface(context),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('ROUND ${(i + 1).toString().padLeft(2, "0")}',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                              fontSize: 12)),
                      const Spacer(),
                      Text(r.$3)
                    ]),
                    const SizedBox(height: 6),
                    Text(r.$1, style: Theme.of(context).textTheme.titleLarge),
                    Text(r.$2, style: Theme.of(context).textTheme.bodySmall),
                    const Divider(height: 22),
                    for (final item in [
                      ('Sprint winner', r.$4),
                      if (r.$5.contains(' Feature Race 2 ')) ...[
                        (
                          'Feature 1 winner',
                          r.$5.split(' Feature Race 2 ').first.substring(2)
                        ),
                        (
                          'Feature 2 winner',
                          r.$5.split(' Feature Race 2 ').last
                        )
                      ] else
                        ('Feature winner', r.$5)
                    ])
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(children: [
                            Expanded(child: Text(item.$1)),
                            Text(item.$2,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))
                          ]))
                  ]))
      ]);
}
