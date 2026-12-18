import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/race.dart';
import '../core/providers/races_provider.dart';
import '../core/theme/dashboard.dart';
import 'race_weekend_screen.dart';
import 'series.dart';

String raceKey(Race race) => '${race.season}/${race.round}';

class SeasonCalendar extends StatefulWidget {
  const SeasonCalendar({super.key, this.inTour = false});
  final bool inTour;
  @override
  State<SeasonCalendar> createState() => _CalendarState();
}

class _CalendarState extends State<SeasonCalendar> {
  static const key = 'saved_races';
  Set<String>? saved;
  bool utc = false;
  bool f2=false;
  String filter = 'All';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted)
      setState(() => saved = (prefs.getStringList(key) ?? []).toSet());
  }

  bool writing = false;
  Future<void> toggle(String id) async {
    if (writing || saved == null) return;
    final next = {...saved!};
    if (!next.remove(id)) next.add(id);
    setState(() => writing = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setStringList(key, next.toList()))
        throw StateError('Storage unavailable');
      if (mounted) setState(() => saved = next);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save your selection. Try again.')));
    } finally {
      if (mounted) setState(() => writing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<RacesProvider>();

    final rows = data.races
        .where((r) => switch (filter) {
              'Saved' => saved?.contains(raceKey(r)) == true,
              'Sprints' => r.sprintDate != null,
              _ => true
            })
        .toList();
    final next = data.races
        .where((r) => r.raceDateTime?.isAfter(DateTime.now()) == true)
        .firstOrNull;
    final date = DateFormat('EEE d MMM  •  HH:mm');
    return Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: !widget.inTour,
            title: FittedBox(
                child: Row(children: [
              Container(
                  width: 4,
                  height: 19,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              const Text('Race calendar')
            ])),
            bottom: widget.inTour?null:SeriesSwitch(f2,(v)=>setState(()=>f2=v)),
            actions: f2?[]:[
              IconButton(
                  tooltip: 'Map & flag credits',
                  icon: const Icon(Icons.info_outline, size: 19),
                  onPressed: () async {
                    final license =
                        await rootBundle.loadString('assets/flags/LICENSE.txt');
                    if (context.mounted)
                      showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                              title: const Text('Map & flag credits'),
                              content: SingleChildScrollView(
                                  child: SelectableText(
                                      'Circuit outlines © 2024–2026 Jules Roy, F1 Circuits SVG. Files renamed by circuit ID.\nhttps://github.com/f1db/f1-circuits-svg\nCC BY 4.0 • https://creativecommons.org/licenses/by/4.0/\n\nFlags • https://github.com/lipis/flag-icons\n\n$license'))));
                  }),
              TextButton.icon(
                  icon: const Icon(Icons.public, size: 17),
                  label: Text(utc ? 'UTC' : 'Local'),
                  onPressed: () => setState(() => utc = !utc))
            ]),
        body: f2?const F2Calendar():SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          child: SegmentedButton<String>(
                              expandedInsets: EdgeInsets.zero,
                              showSelectedIcon: false,
                              segments: [
                                for (final f in ['All', 'Sprints', 'Saved'])
                                  ButtonSegment(value: f, label: Text(f))
                              ],
                              selected: {filter},
                              onSelectionChanged: (v) =>
                                  setState(() => filter = v.first))),
                      if (data.races.isNotEmpty)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(
                                '${data.races.first.season}   /   ${rows.length} ${rows.length == 1 ? 'round' : 'rounds'}   •   ${utc ? "UTC" : "Phone time"}',
                                style: const TextStyle(color: Colors.white70))),
                      if (data.isLoading || saved == null)
                        const LinearProgressIndicator()
                      else if (data.races.isEmpty)
                        TextButton(
                            onPressed: () => data.loadRaces(),
                            child: const Text('Calendar unavailable • Retry'))
                      else if (rows.isEmpty)
                        Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(filter == 'Saved'
                                ? 'Tap the bookmark beside a race to save it here.'
                                : 'No sprint weekends listed.'))
                      else
                        Expanded(
                            child: ListView.builder(
                                padding: const EdgeInsets.all(12),
                                itemCount: rows.length,
                                itemBuilder: (context, index) {
                                  final r = rows[index];
                                  final id = raceKey(r);
                                  final time = r.raceDateTime;
                                  final pinned = saved!.contains(id);
                                  return _RaceTile(
                                      key: ValueKey(id),
                                      race: r,
                                      next: r == next,
                                      pinned: pinned,
                                      time: time == null || r.time == null
                                          ? r.date
                                          : date.format(utc
                                              ? time.toUtc()
                                              : time.toLocal()),
                                      save: writing ? null : () => toggle(id),
                                      onTap: () => showModalBottomSheet(
                                          context: context,
                                          showDragHandle: true,
                                          useSafeArea: true,
                                          builder: (sheet) => SafeArea(
                                                  child: ListView(
                                                      shrinkWrap: true,
                                                      padding: const EdgeInsets
                                                          .fromLTRB(
                                                          16, 0, 16, 24),
                                                      children: [
                                                    ListTile(
                                                        title: Text(r.raceName),
                                                        subtitle: Text(r.circuit
                                                            .circuitName)),
                                                    if (circuitFlags
                                                        .containsKey(r
                                                            .circuit.circuitId))
                                                      Center(
                                                          child:
                                                              _Track(r, 152)),
                                                    for (final s
                                                        in weekendSlots(r))
                                                      ListTile(
                                                          dense: true,
                                                          title: Text(s.name),
                                                          subtitle: Text(
                                                              date.format(utc
                                                                  ? s.start
                                                                      .toUtc()
                                                                  : s.start)),
                                                          trailing: Text(utc
                                                              ? 'UTC'
                                                              : 'Local')),
                                                    if (!widget.inTour)
                                                      FilledButton(
                                                          onPressed: () {
                                                            Navigator.pop(
                                                                sheet);
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                    builder: (_) =>
                                                                        RaceWeekendScreen(
                                                                            raceRound:
                                                                                r.round)));
                                                          },
                                                          child: const Text(
                                                              'Results & reminders  •  PRO'))
                                                  ]))));
                                }))
                    ])))));
  }
}

const circuitFlags = {
  'albert_park': 'au',
  'shanghai': 'cn',
  'suzuka': 'jp',
  'miami': 'us',
  'villeneuve': 'ca',
  'monaco': 'mc',
  'catalunya': 'es',
  'red_bull_ring': 'at',
  'silverstone': 'gb',
  'spa': 'be',
  'hungaroring': 'hu',
  'zandvoort': 'nl',
  'monza': 'it',
  'madring': 'es',
  'baku': 'az',
  'sepang': 'my',
  'marina_bay': 'sg',
  'americas': 'us',
  'rodriguez': 'mx',
  'interlagos': 'br',
  'vegas': 'us',
  'losail': 'qa',
  'yas_marina': 'ae',
};

class _Track extends StatelessWidget {
  const _Track(this.race, this.size);
  final Race race;
  final double size;
  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/images/circuits/${race.circuit.circuitId}.svg',
          width: size, height: size, semanticsLabel: race.circuit.circuitName);
}

class _RaceTile extends StatelessWidget {
  const _RaceTile(
      {super.key,
      required this.race,
      required this.time,
      required this.next,
      required this.pinned,
      required this.save,
      required this.onTap});
  final Race race;
  final String time;
  final bool next, pinned;
  final VoidCallback? save;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final flag = circuitFlags[race.circuit.circuitId];
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(16),
            child: Ink(
                decoration: raceSurface(context, highlight: next),
                child: InkWell(
                    onTap: onTap,
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(15, 12, 0, 12),
                        child: Row(children: [
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Row(children: [
                                  if (flag != null) ...[
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(3),
                                        child: SvgPicture.asset(
                                            'assets/flags/$flag.svg',
                                            width: 24,
                                            height: 18,
                                            semanticsLabel:
                                                race.circuit.country)),
                                    const SizedBox(width: 9)
                                  ],
                                  Flexible(
                                      child: Text(
                                          [
                                            'R${race.round.toString().padLeft(2, '0')}',
                                            if (next) 'NEXT',
                                            if (race.sprintDate != null)
                                              'SPRINT'
                                          ].join('  /  '),
                                          style: TextStyle(
                                              color: Color.lerp(
                                                  color, Colors.white, .2),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 11,
                                              letterSpacing: 1)))
                                ]),
                                const SizedBox(height: 8),
                                Text(race.raceName,
                                    style: const TextStyle(
                                        fontFamily: 'Montserrat',
                                        letterSpacing: -.4,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(time,
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 13))
                              ])),
                          if (flag != null)
                            _Track(
                                race,
                                MediaQuery.sizeOf(context).width < 360
                                    ? 58
                                    : 80),
                          IconButton(
                              tooltip:
                                  pinned ? 'Remove saved race' : 'Save race',
                              icon: Icon(
                                  pinned
                                      ? Icons.bookmark
                                      : Icons.bookmark_outline,
                                  color: pinned ? color : Colors.white60,
                                  size: 21),
                              onPressed: save)
                        ]))))));
  }
}
