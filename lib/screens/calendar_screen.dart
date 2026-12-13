import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/race.dart';
import '../core/providers/races_provider.dart';
import '../core/theme/dashboard.dart';
import 'race_weekend_screen.dart';

String raceKey(Race race) => '${race.season}/${race.round}';

class SeasonCalendar extends StatefulWidget {
  const SeasonCalendar({super.key});
  @override
  State<SeasonCalendar> createState() => _CalendarState();
}

class _CalendarState extends State<SeasonCalendar> {
  static const key = 'saved_races';
  Set<String>? saved;
  bool utc = false;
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
    final color = Theme.of(context).colorScheme.primary;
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
            title: const FittedBox(child: Text('Race calendar')),
            actions: [
              TextButton.icon(
                  icon: const Icon(Icons.public, size: 17),
                  label: Text(utc ? 'UTC' : 'Local'),
                  onPressed: () => setState(() => utc = !utc))
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Column(children: [
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: SegmentedButton<String>(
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
                                '${data.races.first.season}   /   ${rows.length} rounds   •   ${utc ? "UTC" : "Phone time"}',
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
                                  return Container(
                                      key: ValueKey(id),
                                      margin: const EdgeInsets.only(bottom: 10),
                                      decoration: r == next
                                          ? dashboardPanel(color)
                                          : BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: .055),
                                              borderRadius:
                                                  BorderRadius.circular(16)),
                                      child: Material(
                                          type: MaterialType.transparency,
                                          child: ListTile(
                                              contentPadding:
                                                  const EdgeInsets.fromLTRB(
                                                      16, 6, 6, 6),
                                              title: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                        [
                                                          'R${r.round.toString().padLeft(2, "0")}',
                                                          if (r == next) 'NEXT',
                                                          if (r.sprintDate !=
                                                              null)
                                                            'SPRINT'
                                                        ].join('   /   '),
                                                        style: TextStyle(
                                                            color: color,
                                                            fontSize: 12,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            letterSpacing: 1)),
                                                    const SizedBox(height: 4),
                                                    Text(r.raceName,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold))
                                                  ]),
                                              subtitle: Text(
                                                  time == null || r.time == null
                                                      ? r.date
                                                      : date.format(utc
                                                          ? time.toUtc()
                                                          : time.toLocal())),
                                              trailing: IconButton(
                                                  tooltip: pinned
                                                      ? 'Remove saved race'
                                                      : 'Save race',
                                                  icon: Icon(pinned ? Icons.bookmark : Icons.bookmark_outline, color: pinned ? color : null),
                                                  onPressed: writing ? null : () => toggle(id)),
                                              onTap: () => showModalBottomSheet(
                                                  context: context,
                                                  showDragHandle: true,
                                                  useSafeArea: true,
                                                  builder: (sheet) => SafeArea(
                                                          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), children: [
                                                        ListTile(
                                                            title: Text(
                                                                r.raceName),
                                                            subtitle: Text(r
                                                                .circuit
                                                                .circuitName)),
                                                        for (final s
                                                            in weekendSlots(r))
                                                          ListTile(
                                                              dense: true,
                                                              title:
                                                                  Text(s.name),
                                                              subtitle: Text(
                                                                  date.format(utc
                                                                      ? s.start
                                                                          .toUtc()
                                                                      : s
                                                                          .start)),
                                                              trailing: Text(utc
                                                                  ? 'UTC'
                                                                  : 'Local')),
                                                        FilledButton(
                                                            onPressed: () {
                                                              Navigator.pop(
                                                                  sheet);
                                                              Navigator.push(
                                                                  context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) =>
                                                                          RaceWeekendScreen(
                                                                              raceRound: r.round)));
                                                            },
                                                            child: const Text(
                                                                'Results & reminders  •  PRO'))
                                                      ]))))));
                                }))
                    ])))));
  }
}
