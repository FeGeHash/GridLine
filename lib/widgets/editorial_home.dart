import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/models/standing.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/theme/dashboard.dart';
import '../core/utils/image_resolver.dart';
import '../screens/calendar_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/race_weekend_screen.dart';

class EditorialRaceHero extends StatefulWidget {
  const EditorialRaceHero({super.key});
  @override
  State<EditorialRaceHero> createState() => _EditorialRaceHeroState();
}

class _EditorialRaceHeroState extends State<EditorialRaceHero> {
  Timer? timer;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    timer?.cancel();
    if (TickerMode.of(context)) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RacesProvider>();
    final race = provider.upcomingRaces.where((r) =>
      r.raceDateTime?.isAfter(DateTime.now()) ?? false).firstOrNull;
    final accent = Theme.of(context).colorScheme.primary;
    final target = race?.raceDateTime;
    final duration = target?.difference(DateTime.now()) ?? Duration.zero;
    final diff = duration.isNegative ? Duration.zero : duration;
    final digits = [diff.inDays, diff.inHours % 24, diff.inMinutes % 60, diff.inSeconds % 60];
    const labels = ['DAYS', 'HRS', 'MIN', 'SEC'];
    return RacingFrame(child: Stack(children: [
      if (race != null) Positioned.fill(child: Align(alignment: Alignment.centerRight,
        child: race.circuit.circuitId == 'monaco'
          ? Opacity(opacity: .32, child: Image.asset('assets/images/monaco.webp', width: 240, height: double.infinity, fit: BoxFit.cover))
          : Opacity(opacity: .20, child: SizedBox(width: 155, height: 130,
              child: SvgPicture.asset('assets/images/circuits/${race.circuit.circuitId}.svg',
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                placeholderBuilder: (_) => const Icon(Icons.flag_outlined, size: 80)))))),
      Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        EditorialLabel(race == null ? 'Season status' : 'Next race  /  Round ${race.round}'),
        const SizedBox(height: 10),
        Text(race?.raceName.toUpperCase() ?? (provider.isLoading ? 'LOADING SCHEDULE' : provider.races.isEmpty ? 'SCHEDULE UNAVAILABLE' : 'END OF SEASON'),
          style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, height: 1.04, letterSpacing: -.5)),
        const SizedBox(height: 6),
        if (race != null) Text(race.circuit.circuitName.toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 1.2)),
        if (target != null) ...[
          const SizedBox(height: 14),
          Row(children: [for (int i = 0; i < digits.length; i++) Expanded(child: Container(
            margin: EdgeInsets.only(right: i == 3 ? 0 : 6),
            padding: const EdgeInsets.symmetric(vertical: 9),
            decoration: BoxDecoration(color: const Color(0xff202123), borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xff343537))),
            child: Column(children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(digits[i].toString().padLeft(2, '0'), style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800))),
              Text(labels[i], style: const TextStyle(fontSize: 9, letterSpacing: 1, color: Colors.white70)),
            ])))]),
        ],
        const SizedBox(height: 10),
        Row(children: [
          if (target != null) Expanded(child: Text(DateFormat('EEE dd MMM • HH:mm').format(target.toLocal()), style: const TextStyle(fontSize: 11, color: Colors.white70))) else const Spacer(),
          FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SeasonCalendar())),
            style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.white),
            child: const Text('RACE HUB  →')),
        ]),
      ])),
    ]));
  }
}

class EditorialQuickLinks extends StatelessWidget {
  const EditorialQuickLinks({super.key, required this.onOpenWidgets});
  final VoidCallback onOpenWidgets;
  @override
  Widget build(BuildContext context) {
    final actions = [
      ('Teams', Icons.flag_outlined, () { Navigator.push(context, MaterialPageRoute(builder: (_) => const EditorialStandingsScreen(initialIndex: 1))); }),
      ('Drivers', Icons.person_outline, () { showModalBottomSheet<void>(context: context, useSafeArea: true, isScrollControlled: true, builder: (_) => const DriverPicker()); }),
      ('Widgets', Icons.grid_view_outlined, onOpenWidgets),
    ];
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5), child: Row(children: [
      for (final (i, action) in actions.indexed) Expanded(child: Padding(
        padding: EdgeInsets.only(right: i == 2 ? 0 : 6), child: Material(
          color: const Color(0xff1a1b1d), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Color(0xff343537))),
          child: InkWell(borderRadius: BorderRadius.circular(10), onTap: action.$3, child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 11), child: Column(children: [
              Icon(action.$2, size: 22), const SizedBox(height: 4),
              Text(action.$1.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
            ])))))),
    ]));
  }
}

class EditorialSummary extends StatelessWidget {
  const EditorialSummary({super.key});
  @override
  Widget build(BuildContext context) {
    final standings = context.watch<StandingsProvider>().driverStandings;
    final race = context.watch<RacesProvider>().upcomingRaces.firstOrNull;
    final slots = race == null ? <Slot>[] : weekendSlots(race);
    final accent = Theme.of(context).colorScheme.primary;
    Widget card(Widget child) => Container(
      padding: const EdgeInsets.all(11), decoration: dashboardPanel(accent), child: child);
    final drivers = card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const EditorialLabel('Championship'),
      const SizedBox(height: 7),
      const Text('DRIVER STANDINGS', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      const Divider(),
      if (standings.isEmpty) const Text('Standings unavailable', style: TextStyle(fontSize: 12)),
      for (final d in standings.take(3)) ...[
        Row(children: [
          Text('${d.position}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
          const SizedBox(width: 5),
          ImageResolver.teamImage(d.teamName, width: 17, height: 17),
          const SizedBox(width: 5),
          Expanded(child: Text(d.driverName.split(' ').last.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
          Text(formatStandingPoints(d.points), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ]),
        const Divider(),
      ],
      TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditorialStandingsScreen())),
        child: const Text('Full standings →', style: TextStyle(fontSize: 11))),
    ]));
    final schedule = card(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const EditorialLabel('Race weekend'),
      const SizedBox(height: 7),
      const Text('SCHEDULE', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
      const Divider(),
      if (slots.isEmpty) const Text('No upcoming sessions', style: TextStyle(fontSize: 12)),
      for (final slot in slots) Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
        decoration: BoxDecoration(color: slot.name == 'Race' ? accent.withValues(alpha: .20) : Colors.transparent, borderRadius: BorderRadius.circular(5)),
        child: Row(children: [
          Expanded(child: Text(slot.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10))),
          Text(DateFormat('EEE HH:mm').format(slot.start), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
        ])),
      TextButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SeasonCalendar())),
        child: const Text('Calendar →', style: TextStyle(fontSize: 11))),
    ]));
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: LayoutBuilder(builder: (_, c) => c.maxWidth < 320 || MediaQuery.textScalerOf(context).scale(14) > 18
        ? Column(children: [drivers, const SizedBox(height: 8), schedule])
        : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: drivers), const SizedBox(width: 8), Expanded(child: schedule)])));
  }
}

class EditorialStandingsScreen extends StatelessWidget {
  const EditorialStandingsScreen({super.key, this.initialIndex = 0});
  final int initialIndex;
  @override
  Widget build(BuildContext context) {
    final standings = context.watch<StandingsProvider>();
    final accent = Theme.of(context).colorScheme.primary;
    Widget row(int position, String name, String team, double points, String detail) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: dashboardPanel(accent),
        child: Row(children: [
          Container(width: 32, height: 34, alignment: Alignment.center,
            decoration: BoxDecoration(color: const Color(0xff292a2c), borderRadius: BorderRadius.circular(6)),
            child: Text('$position', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16))),
          const SizedBox(width: 10),
          ImageResolver.teamImage(team, width: 36, height: 32),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            Text(detail, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ])),
          Text(formatStandingPoints(points), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(width: 4),
          const Text('PTS', style: TextStyle(fontSize: 9, color: Colors.white70)),
        ]));
    Widget list(List<Widget> children) => children.isEmpty
      ? const Center(child: Text('Standings unavailable'))
      : ListView.separated(padding: const EdgeInsets.all(14), itemCount: children.length,
        itemBuilder: (_, i) => children[i], separatorBuilder: (_, __) => const SizedBox(height: 7));
    return DefaultTabController(initialIndex: initialIndex, length: 2, child: Scaffold(
      appBar: AppBar(title: const Text('CHAMPIONSHIP'), bottom: const TabBar(tabs: [
        Tab(text: 'DRIVERS'), Tab(text: 'TEAMS'),
      ])),
      body: TabBarView(children: [
        list([for (final d in standings.driverStandings) row(d.position, d.driverName, d.teamName, d.points, d.teamName)]),
        list([for (final t in standings.constructorStandings) row(t.position, t.constructorName, t.constructorName, t.points, '${t.wins} wins')]),
      ]),
    ));
  }
}
