import 'package:intl/intl.dart';
import '../core/services/alerts.dart';
import '../core/api/jolpica_api.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/models/race.dart';
import 'paywall_screen.dart';

class RaceWeekendScreen extends StatelessWidget {
  final int? raceRound;

  const RaceWeekendScreen({super.key, this.raceRound});

  @override
  Widget build(BuildContext context) {
    final proProvider = context.watch<ProProvider>();
    final racesProvider = context.watch<RacesProvider>();

    if (!proProvider.isPro) {
      return const PaywallScreen();
    }

    return Scaffold(
        appBar: AppBar(
            title: const Text('Race weekend • PRO',
                style: TextStyle(fontFamily: 'Inter', letterSpacing: 1))),
        body: SafeArea(
            child: racesProvider.races.isEmpty
                ? Center(
                    child: racesProvider.isLoading
                        ? const CircularProgressIndicator()
                        : TextButton.icon(
                            onPressed: () => racesProvider.loadRaces(),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Schedule unavailable • Retry')))
                : Weekend(racesProvider.races,
                    raceRound ?? racesProvider.nextRace!.round)));
  }
}

class _RaceHeader extends StatelessWidget {
  final Race race;
  final ThemeData theme;

  const _RaceHeader({required this.race, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        image: race.circuit.circuitId == 'monaco'
            ? const DecorationImage(
                image: AssetImage('assets/images/monaco.webp'),
                fit: BoxFit.cover,
                colorFilter:
                    ColorFilter.mode(Color(0xaa060609), BlendMode.srcOver))
            : null,
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.15),
            (theme.colorScheme.tertiary).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ROUND ${race.round}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            race.raceName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            race.circuit.circuitName,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            race.circuit.location,
            style: TextStyle(
              fontSize: 13,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

typedef Slot = ({String name, DateTime start, int index, String? endpoint});
List<Slot> weekendSlots(Race r) {
  final events = [
    ('Practice 1', r.firstPracticeDateTime, null),
    ('Practice 2', r.secondPracticeDateTime, null),
    ('Practice 3', r.thirdPracticeDateTime, null),
    ('Sprint qualifying', r.shootoutDateTime, null),
    ('Sprint', r.sprintDateTime, 'sprint'),
    ('Qualifying', r.qualifyingDateTime, 'qualifying'),
    ('Race', r.raceDateTime, 'results')
  ];
  return [
    for (final (i, e) in events.indexed)
      if (e.$2 != null)
        (name: e.$1, start: e.$2!.toLocal(), index: i, endpoint: e.$3)
  ]..sort((a, b) => a.start.compareTo(b.start));
}

class Weekend extends StatefulWidget {
  const Weekend(this.races, this.initial, {super.key});
  final List<Race> races;
  final int initial;
  @override
  State<Weekend> createState() => _WeekendState();
}

class _WeekendState extends State<Weekend> with WidgetsBindingObserver {
  late int round = widget.initial;
  Set<int> pending = {};
  Timer? timer;
  void _syncClock() {
    timer?.cancel();
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        !TickerMode.of(context)) return;
    final race = widget.races.where((r) => r.round == round).firstOrNull ??
        widget.races.last;
    if (race.raceDateTime?.isAfter(DateTime.now()) != true) return;
    timer = Timer.periodic(const Duration(minutes: 1), (t) {
      if (!race.raceDateTime!.isAfter(DateTime.now())) t.cancel();
      setState(() {});
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    timer?.cancel();
    if (state == AppLifecycleState.resumed) {
      _syncClock();
      setState(() {});
    }
  }

  bool saving = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (supportsAlerts &&
        widget.races
            .any((r) => r.raceDateTime?.isAfter(DateTime.now()) == true))
      loadPending();
  }

  Future<void> loadPending() async {
    final requests = await notifications.pendingNotificationRequests();
    if (mounted) setState(() => pending = requests.map((r) => r.id).toSet());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  Future<void> toggle(Race race, Slot s, int id) async {
    setState(() => saving = true);
    try {
      if (pending.contains(id)) {
        await notifications.cancel(id: id);
      } else {
        await reminder(id, race.raceName, s.name, s.start);
      }
      await loadPending();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not update reminder. Check notification permissions.')));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final race = widget.races.where((r) => r.round == round).firstOrNull ??
        widget.races.last;
    final slots = weekendSlots(race);
    final now = DateTime.now();
    final next = slots.where((s) => s.start.isAfter(now)).firstOrNull;
    final wait = next?.start.difference(now);
    return ListView(padding: const EdgeInsets.all(16), children: [
      DropdownButton<int>(
          isExpanded: true,
          value: race.round,
          items: [
            for (final r in widget.races)
              DropdownMenuItem(
                  value: r.round,
                  child: Text('${r.season}  /  R${r.round}   ${r.raceName}',
                      overflow: TextOverflow.ellipsis))
          ],
          onChanged: (v) {
            setState(() => round = v!);
            _syncClock();
          }),
      _RaceHeader(race: race, theme: Theme.of(context)),
      const SizedBox(height: 18),
      Text(
          next == null
              ? 'Weekend schedule  •  Local time'
              : '${next.name}  •  ${wait!.inDays}d ${wait.inHours % 24}h ${wait.inMinutes % 60}m',
          style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      if (next != null)
        Text(supportsAlerts
            ? 'Local time  •  Set a reminder about 15 min before a session. Android may delay delivery.'
            : 'Local time'),
      for (final s in slots)
        Builder(builder: (context) {
          final id = int.parse(race.season) * 1000 + race.round * 10 + s.index;
          return Card(
              child: ListTile(
                  leading: Container(
                      alignment: Alignment.center,
                      width: 46,
                      height: 38,
                      decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: .14),
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(
                          const [
                            'FP1',
                            'FP2',
                            'FP3',
                            'SQ',
                            'SPR',
                            'Q',
                            'GP'
                          ][s.index],
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              color: Theme.of(context).colorScheme.primary))),
                  title: Text(s.name),
                  subtitle:
                      Text(DateFormat('EEE d MMM  •  HH:mm').format(s.start)),
                  trailing: supportsAlerts &&
                          (pending.contains(id) ||
                              s.start.difference(now).inMinutes > 15)
                      ? IconButton(
                          tooltip: pending.contains(id)
                              ? 'Cancel reminder'
                              : 'Set reminder',
                          onPressed: saving ? null : () => toggle(race, s, id),
                          icon: Icon(pending.contains(id) ? Icons.notifications_active : Icons.notifications_none))
                      : null));
        }),
      const SizedBox(height: 16),
      const Text('SESSION RESULTS'),
      for (final s in slots)
        if (s.endpoint != null && !s.start.isAfter(now))
          Classification(
              key: ValueKey((race.season, race.round, s.index)),
              race: race,
              slot: s),
      const Text(
          'Race, sprint and qualifying results appear after publication. Practice times are schedule only.')
    ]);
  }
}

class Classification extends StatefulWidget {
  const Classification({required this.race, required this.slot, super.key});
  final Race race;
  final Slot slot;
  @override
  State<Classification> createState() => _ClassificationState();
}

class _ClassificationState extends State<Classification> {
  Future<List<Map<String, dynamic>>>? data;
  Timer? _poll;
  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void load() => setState(() =>
      data = JolpicaApi().classification(widget.race, widget.slot.endpoint!));
  @override
  Widget build(BuildContext context) => ExpansionTile(
          title: Text(widget.slot.name),
          onExpansionChanged: (open) {
            _poll?.cancel();
            if (open) {
              load();
              _poll = Timer.periodic(const Duration(minutes: 3), (_) {
                if (mounted &&
                    WidgetsBinding.instance.lifecycleState ==
                        AppLifecycleState.resumed &&
                    ModalRoute.isCurrentOf(context) == true &&
                    DateTime.now().isAfter(widget.slot.start) &&
                    DateTime.now().difference(widget.slot.start).inHours < 24)
                  load();
              });
            }
          },
          children: [
            FutureBuilder(
                future: data,
                builder: (context, snap) {
                  if (!snap.hasError && !snap.hasData)
                    return const LinearProgressIndicator();
                  if (snap.data?.isNotEmpty != true)
                    return TextButton(
                        onPressed: load,
                        child: const Text('Results unavailable • Retry'));
                  return Column(children: [
                    for (final row in snap.data!)
                      ListTile(
                          leading: Text(
                              row['positionText'] ?? row['position'] ?? '–'),
                          title: Text(row['Driver']['familyName']),
                          subtitle: Text(row['Constructor']['name']),
                          trailing: Text(row['Q3'] ??
                              row['Q2'] ??
                              row['Q1'] ??
                              "${row['points']} pts"))
                  ]);
                })
          ]);
}
