import '../core/theme/dashboard.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../core/models/race.dart';
import '../core/models/standing.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/utils/image_resolver.dart';
import 'alerts_screen.dart';
import 'calendar_screen.dart';
import 'duel_screen.dart';

import 'pit_wall.dart';
import 'race_weekend_screen.dart';
import 'records_screen.dart';
import 'rewards_screen.dart';
import 'series.dart';
import 'season_archive.dart';
import 'settings_screen.dart';
import 'widgets_screen.dart';

Color _accent(BuildContext c) => Theme.of(c).colorScheme.primary;
Color _accentText(BuildContext c) {
  final color = _accent(c);
  return color.computeLuminance() < .28
      ? Color.lerp(color, Colors.white, .32)!
      : color;
}

String _trackPhoto(Race? race) => race?.circuit.circuitId == 'monaco'
    ? 'assets/images/monaco.webp'
    : 'assets/images/ring.png';
void _open(BuildContext c, Widget page) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));
Widget _fit(Widget child) => FittedBox(
    fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);
Widget _title(String text, double size) => _fit(Text(text.toUpperCase(),
    style: TextStyle(
        fontFamily: 'Montserrat',
        fontSize: size,
        fontWeight: FontWeight.w800,
        height: 1.02,
        letterSpacing: -size * .045,
        color: Colors.white)));
Widget _micro(String text, [double spacing = 2.3]) =>
    _fit(Text(text.toUpperCase(),
        style: TextStyle(
            fontSize: 8.5,
            letterSpacing: spacing * .87,
            fontWeight: FontWeight.w600,
            color: Colors.white)));
Widget _label(BuildContext c, String text) => _fit(Text(text.toUpperCase(),
    style: TextStyle(
        fontSize: 10,
        letterSpacing: 1.55,
        fontWeight: FontWeight.w800,
        color: _accentText(c))));
Widget _panel(Widget child,
        {VoidCallback? tap, EdgeInsets padding = EdgeInsets.zero}) =>
    Builder(
        builder: (context) => Container(
            clipBehavior: Clip.antiAlias,
            decoration: raceSurface(context),
            child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                    highlightColor: const Color(0x33ed2536),
                    splashColor: const Color(0x55ed2536),
                    onTap: tap,
                    child: Padding(padding: padding, child: child)))));
void _pick(BuildContext c) => showModalBottomSheet(
    context: c,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const DriverPicker());

class GridHome extends StatelessWidget {
  const GridHome({super.key, this.classic = false});
  final bool classic;
  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<RacesProvider>();
    final table = context.watch<StandingsProvider>();
    final r = calendar.nextRace;
    void hub() {
      if (r != null) {
        _showRace(context, r);
      } else if (!calendar.isLoading) {
        calendar.loadRaces();
      }
    }

    return Scaffold(
        body: SafeArea(
            bottom: false,
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: RefreshIndicator(
                        onRefresh: () async {
                          await Future.wait(
                              [calendar.loadRaces(), table.loadStandings()]);
                        },
                        child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const _Wordmark(),
                              if (classic)
                                _ClassicRace(r, hub)
                              else
                                _HeroRace(r, hub),
                              const SizedBox(height: 11),
                              Row(spacing: 8, children: [
                                for (final (icon, label, page) in const [
                                  (
                                    Icons.quiz_outlined,
                                    'Quiz',
                                    RewardsScreen()
                                  ),
                                  (
                                    Icons.sports_score_rounded,
                                    'Predictions',
                                    PitWall(predictions: true)
                                  )
                                ])
                                  Expanded(
                                      child: _panel(
                                          SizedBox(
                                              height: 62,
                                              child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(icon,
                                                        size: 22,
                                                        color: _accentText(
                                                            context)),
                                                    const SizedBox(width: 8),
                                                    Flexible(
                                                        child: _fit(Text(label,
                                                            style: const TextStyle(
                                                                fontSize: 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800))))
                                                  ])),
                                          tap: () => _open(context, page)))
                              ]),
                              const SizedBox(height: 8),
                              const _QuickLinks(),
                              const SizedBox(height: 15),
                              if (classic)
                                _ClassicDriver(table)
                              else
                                const _Spotlight(),
                              const SizedBox(height: 16),
                              _TimingBoard(r, hub, table),
                            ]))))));
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();
  @override
  Widget build(BuildContext context) => SizedBox(
      height: 68,
      child: Row(children: [
        SvgPicture.string(
            '<svg viewBox="0 0 42 32" xmlns="http://www.w3.org/2000/svg"><path fill="white" d="M41 2H17Q12 2 9 7L1 22Q-2 30 7 30H28L36 14H20L16 20H25L23 24H10L18 9H37ZM5 2H12L8 9H1Z"/></svg>',
            width: 35,
            height: 29,
            colorFilter: ColorFilter.mode(_accent(context), BlendMode.srcIn)),
        const SizedBox(width: 8),
        Expanded(
            child: Align(
                alignment: Alignment.centerLeft,
                child: Transform(
                    transform: Matrix4.skewX(-.15),
                    alignment: Alignment.center,
                    child: _title('Gridline', 21)))),
        IconButton(
            tooltip: 'Search GridLine',
            onPressed: () => _search(context),
            icon: const Icon(Icons.search_rounded, color: Colors.white)),
        const DriverBell()
      ]));
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks();
  @override
  Widget build(BuildContext context) => Row(spacing: 8, children: [
        for (final (icon, label, screen) in const [
          (Icons.groups_outlined, 'Teams', GridStandings(teams: true)),
          (Icons.speed_rounded, 'Pit Wall', PitWall()),
          (Icons.sports_motorsports_outlined, 'Drivers', GridStandings()),
          (Icons.emoji_events_outlined, 'Records', RecordsScreen())
        ])
          Expanded(
              child: Material(
                  color: Theme.of(context).colorScheme.surface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                          width: .8,
                          color: Theme.of(context).colorScheme.outline)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                      onTap: () => _open(context, screen),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 11, horizontal: 4),
                          child: Column(children: [
                            Icon(icon,
                                size: 22,
                                color: Colors.white.withValues(alpha: .93)),
                            const SizedBox(height: 5),
                            _fit(Text(label,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11.5,
                                    color: Colors.white)))
                          ])))))
      ]);
}

class _TimingBoard extends StatefulWidget {
  const _TimingBoard(this.race, this.hub, this.table);
  final Race? race;
  final VoidCallback hub;
  final StandingsProvider table;
  @override
  State<_TimingBoard> createState() => _TimingBoardState();
}

class _TimingBoardState extends State<_TimingBoard> {
  bool ranks = false;
  @override
  Widget build(BuildContext context) {
    final r = widget.race;
    final accent = _accent(context);
    final open =
        ranks ? () => _open(context, const GridStandings()) : widget.hub;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        for (final (i, title) in ['Weekend', 'Drivers’ table'].indexed)
          Expanded(
              child: Semantics(
                  selected: ranks == (i == 1),
                  button: true,
                  child: InkWell(
                      onTap: () => setState(() => ranks = i == 1),
                      child: Padding(
                          padding: const EdgeInsets.only(
                              right: 18, top: 8, bottom: 9),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _fit(Text(title,
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: ranks == (i == 1)
                                            ? Colors.white
                                            : Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                        letterSpacing: -.55))),
                                const SizedBox(height: 7),
                                AnimatedContainer(
                                    duration: const Duration(milliseconds: 170),
                                    width: ranks == (i == 1) ? 26 : 0,
                                    height: 3,
                                    color: accent)
                              ]))))),
        const SizedBox(width: 8),
        IconButton(
            onPressed: open,
            tooltip: ranks ? 'All standings' : 'Circuit guide',
            icon: Icon(Icons.north_east_rounded, size: 19, color: accent))
      ]),
      if (ranks) ...[
        if (widget.table.driverStandings.isEmpty)
          TextButton(
              onPressed: open, child: const Text('View driver standings')),
        for (final d in widget.table.driverStandings.take(5))
          SizedBox(
              height: 44,
              child: InkWell(
                  onTap: open,
                  child: Row(children: [
                    SizedBox(
                        width: 32,
                        child:
                            _title(d.position.toString().padLeft(2, '0'), 14)),
                    ImageResolver.teamImage(d.constructorId ?? d.teamName,
                        width: 28, height: 20),
                    const SizedBox(width: 13),
                    Expanded(
                        child: _fit(Text(d.driverName,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)))),
                    _title(_points(d.points), 14),
                    const SizedBox(width: 5),
                    _micro('PTS', 1)
                  ])))
      ] else if (r != null) ...[
        for (final slot in weekendSlots(r))
          InkWell(
              onTap: open,
              child: Container(
                  height: 45,
                  decoration: BoxDecoration(
                      border: Border(
                          bottom: BorderSide(
                              color: Theme.of(context).colorScheme.outline,
                              width: .65))),
                  child: Row(children: [
                    Container(
                        width: 3,
                        height: 16,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: slot.name == 'Race'
                                ? accent
                                : slot.name.contains('Qualifying')
                                    ? const Color(0xffffba68)
                                    : const Color(0xff92959c))),
                    const SizedBox(width: 10),
                    Expanded(
                        flex: 3,
                        child: _fit(Text(
                            DateFormat('EEE d MMM')
                                .format(slot.start)
                                .toUpperCase(),
                            style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .5,
                                color: Color(0xffbfc1c6))))),
                    Expanded(
                        flex: 4,
                        child: _fit(Text(slot.name,
                            style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: slot.name == 'Race'
                                    ? accent
                                    : Colors.white)))),
                    Text(DateFormat('HH:mm').format(slot.start),
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            fontFeatures: [FontFeature.tabularFigures()]))
                  ]))),
        const SizedBox(height: 10),
        Text('Times shown in your local time zone',
            style: Theme.of(context).textTheme.bodySmall)
      ] else
        TextButton(onPressed: open, child: const Text('Load race calendar'))
    ]);
  }
}

Widget _map(Race r, double size, {Color color = Colors.white}) =>
    circuitFlags.containsKey(r.circuit.circuitId)
        ? SvgPicture.asset('assets/images/circuits/${r.circuit.circuitId}.svg',
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn))
        : Icon(Icons.sports_score, size: size * .6, color: color);
String _points(double value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '');

class _Plot extends CustomPainter {
  const _Plot();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0x24ffffff)
      ..strokeWidth = .5;
    for (double x = 0; x < size.width; x += 19) {
      for (double y = 0; y < size.height; y += 19) {
        canvas.drawCircle(Offset(x, y), 1, pen);
      }
    }
    pen.color = const Color(0x18ffffff);
    for (double y = 19; y < size.height; y += 76) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
    for (double x = 19; x < size.width; x += 76) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
    }
  }

  @override
  bool shouldRepaint(_Plot oldDelegate) => false;
}

class _HeroRace extends StatelessWidget {
  const _HeroRace(this.r, this.hub);
  final Race? r;
  final VoidCallback hub;
  @override
  Widget build(BuildContext context) {
    final race = r;
    final accent = _accent(context);
    final scheme = Theme.of(context).colorScheme;
    final flag = circuitFlags[race?.circuit.circuitId];
    final date = race?.raceDateTime;
    final name =
        race?.raceName.replaceFirst(RegExp(r' Grand Prix$'), '') ?? 'Race';
    final busy = context.watch<RacesProvider>().isLoading;
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(23),
            color: scheme.surface,
            border: Border.all(color: scheme.outline, width: .8)),
        child: Stack(children: [
          Positioned.fill(
              child: Image.asset(_trackPhoto(race),
                  fit: BoxFit.cover, alignment: const Alignment(.58, 0))),
          const Positioned.fill(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
            Color(0xe5090a0c),
            Color(0xa3090a0c),
            Color(0x00090a0c)
          ], stops: [
            0,
            .37,
            .79
          ])))),
          const Positioned.fill(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                Color(0x18000000),
                Color(0x03000000),
                Color(0xd80a0b0c),
                Color(0xfc101113)
              ],
                          stops: [
                0,
                .49,
                .79,
                1
              ])))),
          Material(
              type: MaterialType.transparency,
              child: InkWell(
                  onTap: busy && r == null ? null : hub,
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 15, 14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              if (flag != null) ...[
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: SvgPicture.asset(
                                        'assets/flags/$flag.svg',
                                        width: 20,
                                        height: 14,
                                        fit: BoxFit.cover)),
                                const SizedBox(width: 8)
                              ],
                              if (race != null) ...[
                                _micro(
                                    'RD ${race.round.toString().padLeft(2, '0')}',
                                    1.1),
                                const SizedBox(width: 9),
                                Container(
                                    width: 1,
                                    height: 10,
                                    color: Colors.white38),
                                const SizedBox(width: 9)
                              ],
                              Expanded(child: _RaceLabel(date))
                            ]),
                            const SizedBox(height: 16),
                            FractionallySizedBox(
                                widthFactor: .74,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _title(name, 30),
                                      const SizedBox(height: 3),
                                      _title(
                                          race == null
                                              ? 'Calendar'
                                              : 'Grand Prix',
                                          28),
                                      const SizedBox(height: 9),
                                      _fit(Text(
                                          race == null
                                              ? (busy
                                                  ? 'Loading…'
                                                  : 'Schedule unavailable')
                                              : [
                                                  race.circuit.circuitName,
                                                  race.circuit.locality
                                                ].nonNulls.join('  ·  '),
                                          style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Color(0xffe6e6e8),
                                              fontWeight: FontWeight.w500)))
                                    ])),
                            const SizedBox(height: 17),
                            Container(height: .65, color: Colors.white24),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: _fit(date == null
                                          ? _micro(busy ? 'Loading' : 'Offline')
                                          : _Countdown(date)))),
                              const SizedBox(width: 9),
                              Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(24),
                                      color: accent),
                                  child: Row(children: [
                                    Text(race == null ? 'Retry' : 'Race hub',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: scheme.onPrimary)),
                                    const SizedBox(width: 6),
                                    Icon(Icons.arrow_forward_rounded,
                                        size: 16, color: scheme.onPrimary)
                                  ]))
                            ])
                          ]))))
        ]));
  }
}

class _RaceLabel extends StatefulWidget {
  const _RaceLabel(this.date);
  final DateTime? date;
  @override
  State<_RaceLabel> createState() => _RaceLabelState();
}

class _RaceLabelState extends State<_RaceLabel> {
  Timer? timer;
  void schedule() {
    timer?.cancel();
    final remaining = widget.date?.difference(DateTime.now());
    if (remaining != null && !remaining.isNegative)
      timer = Timer(remaining, () => setState(() {}));
  }

  @override
  void initState() {
    super.initState();
    schedule();
  }

  @override
  void didUpdateWidget(_RaceLabel old) {
    super.didUpdateWidget(old);
    if (widget.date != old.date) schedule();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _label(
      context,
      widget.date == null
          ? 'Season'
          : widget.date!.isAfter(DateTime.now())
              ? 'Next race'
              : 'Latest race');
}

class _Countdown extends StatefulWidget {
  const _Countdown(this.date, {this.boxed = false});
  final bool boxed;
  final DateTime date;
  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? timer;
  void sync() {
    timer?.cancel();
    if (TickerMode.valuesOf(context).enabled &&
        widget.date.isAfter(DateTime.now())) {
      timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!widget.date.isAfter(DateTime.now())) t.cancel();
        setState(() {});
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }

  @override
  void didUpdateWidget(_Countdown old) {
    super.didUpdateWidget(old);
    if (widget.date != old.date) sync();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diff = widget.date.difference(DateTime.now());
    final local = widget.date.toLocal();
    if (diff.isNegative) {
      return Row(children: [
        Container(height: 42, width: 3, color: _accent(context)),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _micro(DateFormat('EEEE').format(local)),
          const SizedBox(height: 4),
          _title(DateFormat('d MMM yyyy').format(local), 18)
        ])
      ]);
    }
    final cells = [
      for (final part in [
        (diff.inDays, 'Days'),
        (diff.inHours % 24, 'Hrs'),
        (diff.inMinutes % 60, 'Min'),
        (diff.inSeconds % 60, 'Sec')
      ])
        (part.$1.toString().padLeft(2, '0'), part.$2)
    ];
    if (widget.boxed)
      return Row(spacing: 6, children: [
        for (final cell in cells)
          Expanded(
              child: Container(
                  height: 66,
                  decoration: BoxDecoration(
                      color: const Color(0xff202123),
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white12)),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _title(cell.$1, 24),
                        const SizedBox(height: 6),
                        _micro(cell.$2, 1.8)
                      ])))
      ]);
    return Row(children: [
      for (final (index, cell) in cells.indexed) ...[
        if (index != 0)
          const Padding(
              padding: EdgeInsets.fromLTRB(8, 0, 8, 13),
              child: Text(':',
                  style: TextStyle(
                      color: Colors.white38,
                      fontSize: 19,
                      fontWeight: FontWeight.w700))),
        Column(children: [
          AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: SlideTransition(
                      position:
                          Tween(begin: const Offset(0, .15), end: Offset.zero)
                              .animate(a),
                      child: child)),
              child: Text(cell.$1,
                  key: ValueKey(cell.$1),
                  style: const TextStyle(
                      fontSize: 23,
                      letterSpacing: -.85,
                      height: 1.04,
                      fontFeatures: [FontFeature.tabularFigures()],
                      fontWeight: FontWeight.w700))),
          const SizedBox(height: 4),
          _micro(cell.$2, 1.15)
        ])
      ]
    ]);
  }
}

class _DriverBackdrop extends StatelessWidget {
  const _DriverBackdrop(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
            Color.lerp(surface, Colors.white, .045)!,
            Color.lerp(surface, Colors.black, .45)!
          ]))),
      DecoratedBox(
          decoration: BoxDecoration(
              gradient: RadialGradient(
                  center: const Alignment(1, .75),
                  radius: .85,
                  colors: [color.withValues(alpha: .42), Colors.transparent]))),
      for (final band in const [
        (.59, .105, 1.0),
        (.715, .017, .68),
        (.935, .11, .21)
      ])
        Align(
            alignment: Alignment(band.$1 * 2 - 1, 0),
            child: FractionallySizedBox(
                widthFactor: band.$2,
                heightFactor: 1,
                child: Transform(
                    transform: Matrix4.skewX(-.56),
                    alignment: Alignment.center,
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                          color.withValues(alpha: band.$3),
                          color.withValues(alpha: .26 * band.$3),
                          color.withValues(alpha: band.$3)
                        ]))))))
    ]);
  }
}

class _Spotlight extends StatelessWidget {
  const _Spotlight();
  @override
  Widget build(BuildContext context) {
    final favorite = context.watch<FavoritesProvider>().favoriteDriverId;
    final id = favorite ?? 'max_verstappen';
    final row = context
        .watch<StandingsProvider>()
        .driverStandings
        .where((d) => d.driverId == id)
        .firstOrNull;
    final driver = context.watch<DriversProvider>().getDriverById(id);
    final full = row?.driverName ??
        driver?.fullName ??
        (id == 'max_verstappen' ? 'Max Verstappen' : id.replaceAll('_', ' '));
    final team = row?.constructorId ?? driver?.constructorId;
    final color = _accent(context);

    final label = team == 'red_bull'
        ? 'Red Bull Racing'
        : row?.constructorName ??
            driver?.constructorName ??
            (id == 'max_verstappen' ? 'Red Bull Racing' : 'Gridline');
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(
                color: Theme.of(context).colorScheme.outline, width: .8)),
        height: 165,
        child: Stack(fit: StackFit.expand, children: [
          _DriverBackdrop(color),
          Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                  widthFactor: .45,
                  heightFactor: 1,
                  child: FittedBox(
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      clipBehavior: Clip.hardEdge,
                      child: Transform.scale(
                          scale: id.startsWith('f2_')
                              ? 1
                              : id == 'leclerc'
                                  ? 1.03
                                  : 1.38,
                          alignment: const Alignment(0, -.87),
                          child: ImageResolver.heroPortrait(id, full))))),
          Positioned.fill(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: .29)
              ],
                          stops: const [
                .58,
                1
              ])))),
          Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                  widthFactor: .60,
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(17, 14, 0, 13),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Icon(Icons.star_rounded,
                                  size: 15, color: _accent(context)),
                              const SizedBox(width: 6),
                              Flexible(
                                  child: _micro(
                                      favorite == null
                                          ? 'Driver spotlight'
                                          : 'My driver',
                                      1.45))
                            ]),
                            const Spacer(),
                            Flexible(
                                flex: 6,
                                child:
                                    _title(full.replaceFirst(' ', '\n'), 23)),
                            const SizedBox(height: 5),
                            _fit(Text(label,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                    fontWeight: FontWeight.w600))),
                            const Spacer(),
                            _fit(Row(children: [
                              if (row != null) ...[
                                _title('P${row.position}', 15),
                                const SizedBox(width: 12),
                                Container(
                                    width: 1,
                                    height: 13,
                                    color: Colors.white38),
                                const SizedBox(width: 12),
                                _title(_points(row.points), 15),
                                const SizedBox(width: 4),
                                _micro('PTS', 1),
                                const SizedBox(width: 13),
                                _title(row.wins.toString(), 15),
                                const SizedBox(width: 4),
                                _micro(row.wins == 1 ? 'win' : 'wins', 1)
                              ] else if (context
                                      .watch<StandingsProvider>()
                                      .resultF2(id)
                                  case final result?)
                                _micro(
                                    'F2   /   P${result.$1}   /   ${result.$2} PTS',
                                    1.2)
                              else
                                _micro('Choose driver', 1.2)
                            ]))
                          ])))),
          Positioned(
              right: 11,
              top: 11,
              child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.black38),
                  child: const Icon(Icons.swap_horiz_rounded,
                      size: 17, color: Colors.white))),
          Material(
              type: MaterialType.transparency,
              child: InkWell(
                  onTap: () => _pick(context),
                  child:
                      Semantics(label: 'Choose favorite driver', button: true)))
        ]));
  }
}

void _showRace(BuildContext context, Race r) => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
            child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                children: [
              _title(r.raceName, 22),
              Text(r.circuit.circuitName),
              const SizedBox(height: 14),
              ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                      height: 154,
                      child: Stack(fit: StackFit.expand, children: [
                        if (r.circuit.circuitId == 'red_bull_ring' ||
                            r.circuit.circuitId == 'monaco')
                          Image.asset(_trackPhoto(r),
                              fit: BoxFit.cover,
                              color: const Color(0xb20c0d0e),
                              colorBlendMode: BlendMode.srcOver)
                        else
                          ColoredBox(
                              color: Theme.of(context).scaffoldBackgroundColor),
                        const CustomPaint(painter: _Plot()),
                        Center(child: _map(r, 129))
                      ]))),
              const SizedBox(height: 10),
              for (final s in weekendSlots(r))
                ListTile(
                    dense: true,
                    title: Text(s.name),
                    trailing: Text(
                        DateFormat('EEE d MMM  •  HH:mm').format(s.start))),
              FilledButton(
                  onPressed: () {
                    Navigator.pop(sheet);
                    _open(context, RaceWeekendScreen(raceRound: r.round));
                  },
                  child: const Text('Results & reminders  •  PRO'))
            ])));

class GridStandings extends StatefulWidget {
  const GridStandings({super.key, this.teams = false});
  final bool teams;
  @override
  State<GridStandings> createState() => _GridStandingsState();
}

class _GridStandingsState extends State<GridStandings> {
  bool f2 = false;
  @override
  Widget build(BuildContext context) {
    final data = context.watch<StandingsProvider>();
    return DefaultTabController(
        initialIndex: widget.teams ? 1 : 0,
        length: 2,
        child: Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
                title: Row(children: [
                  Container(width: 4, height: 20, color: _accent(context)),
                  const SizedBox(width: 9),
                  Flexible(child: _title('Standings', 21))
                ]),
                actions: [
                  IconButton(
                      onPressed: () => _pick(context),
                      tooltip: 'Favorite driver',
                      icon: const Icon(Icons.star_outline))
                ],
                bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(102),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      SeriesSwitch(f2, (v) => setState(() => f2 = v)),
                      const TabBar(
                          tabs: [Tab(text: 'Drivers'), Tab(text: 'Teams')])
                    ]))),
            body: f2
                ? const TabBarView(
                    children: [F2Table(teams: false), F2Table(teams: true)])
                : TabBarView(children: [
                    for (final (tab, list) in [
                      [
                        for (final d in data.driverStandings)
                          (
                            d.position,
                            d.constructorId ?? d.teamName,
                            d.driverName,
                            d.teamName,
                            d.points
                          )
                      ],
                      [
                        for (final d in data.constructorStandings)
                          (
                            d.position,
                            d.constructorId,
                            d.constructorName,
                            '${d.wins} wins',
                            d.points
                          )
                      ]
                    ].indexed)
                      RefreshIndicator(
                          onRefresh: () => data.loadStandings(),
                          child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(12),
                              children: [
                                if (list.isEmpty)
                                  TextButton(
                                      onPressed: data.isLoading
                                          ? null
                                          : () => data.loadStandings(),
                                      child: Text(data.isLoading
                                          ? 'Loading standings…'
                                          : 'Standings unavailable • Retry')),
                                if (list.isNotEmpty) ...[
                                  _Leader(list.first,
                                      driver: tab == 0
                                          ? data.driverStandings.firstOrNull
                                          : null),
                                  const SizedBox(height: 18),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: Row(children: [
                                        Expanded(
                                            child: _label(
                                                context, 'Classification')),
                                        _micro('Points', 1.8)
                                      ])),
                                  const SizedBox(height: 9),
                                  for (final d in list.skip(1))
                                    Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 6),
                                        child: _panel(
                                            Row(children: [
                                              Container(
                                                  width: 3,
                                                  height: 34,
                                                  color:
                                                      constructorAccent(d.$2) ??
                                                          _accent(context)),
                                              const SizedBox(width: 10),
                                              SizedBox(
                                                  width: 27,
                                                  child: _title(
                                                      d.$1
                                                          .toString()
                                                          .padLeft(2, '0'),
                                                      15)),
                                              if (tab == 1 &&
                                                  ImageResolver.teamAsset(
                                                          d.$2) !=
                                                      null)
                                                Image.asset(
                                                    'assets/images/teams/${ImageResolver.teamAsset(d.$2)}_car.webp',
                                                    width: 78,
                                                    filterQuality:
                                                        FilterQuality.high)
                                              else
                                                ImageResolver.teamImage(d.$2,
                                                    width: 33, height: 22),
                                              const SizedBox(width: 13),
                                              Expanded(
                                                  child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                    _fit(Text(d.$3,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize: 14))),
                                                    const SizedBox(height: 2),
                                                    _fit(Text(d.$4,
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            fontSize: 11)))
                                                  ])),
                                              const SizedBox(width: 8),
                                              _title(_points(d.$5), 16),
                                              const SizedBox(width: 14)
                                            ]),
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 10)))
                                ],
                              ]))
                  ])));
  }
}

class _Leader extends StatelessWidget {
  const _Leader(this.entry, {this.driver});
  final (int, String, String, String, double) entry;
  final DriverStanding? driver;
  @override
  Widget build(BuildContext context) {
    final color = constructorAccent(entry.$2) ?? _accent(context);
    return _panel(SizedBox(
        height: 150,
        child: Stack(fit: StackFit.expand, children: [
          _DriverBackdrop(color),
          Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                  widthFactor: .43,
                  heightFactor: 1,
                  child: driver == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              ImageResolver.teamImage(entry.$2,
                                  width: 58, height: 55),
                              if (ImageResolver.teamAsset(entry.$2)
                                  case final car?)
                                Image.asset(
                                    'assets/images/teams/${car}_car.webp',
                                    filterQuality: FilterQuality.high)
                            ])
                      : FittedBox(
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          child: ImageResolver.heroPortrait(
                              driver!.driverId, entry.$3)))),
          Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                  widthFactor: .59,
                  child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label(context, 'Championship leader'),
                            const Spacer(),
                            Flexible(
                                flex: 5,
                                child: _title(
                                    driver == null
                                        ? entry.$3
                                        : entry.$3.replaceFirst(' ', '\n'),
                                    24)),
                            const Spacer(),
                            _micro(entry.$4, 1.6),
                            const Spacer(),
                            _title('${_points(entry.$5)} PTS', 16)
                          ]))))
        ])));
  }
}

const _tools = [
  ('Settings', Icons.settings_outlined, SettingsScreen()),
  ('Pit Wall', Icons.speed, PitWall()),
  ('Records', Icons.emoji_events_outlined, RecordsScreen()),
  ('Head to head', Icons.compare_arrows, DuelScreen()),
  ('Seasons', Icons.history, SeasonArchive()),
  ('Quiz & rewards', Icons.quiz_outlined, RewardsScreen()),
  ('Predictions', Icons.sports_score, PitWall(predictions: true)),
  ('Widgets', Icons.grid_view, WidgetsScreen())
];

class Explore extends StatelessWidget {
  const Explore({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                      children: [
                        _title('Explore', 25),
                        const SizedBox(height: 20),
                        for (final t in _tools.where((t) => t.$1 != 'Widgets'))
                          Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _panel(ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 5),
                                  leading:
                                      Icon(t.$2, color: _accentText(context)),
                                  title: Text(t.$1,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => _open(context, t.$3))))
                      ])))));
}

void _search(BuildContext context) {
  final races = context.read<RacesProvider>().races;
  final drivers = context.read<StandingsProvider>().driverStandings;
  String query = '';
  showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => StatefulBuilder(
          builder: (c, update) => Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
              child: Column(children: [
                TextField(
                    autofocus: true,
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search races, drivers and tools'),
                    onChanged: (v) =>
                        update(() => query = v.trim().toLowerCase())),
                Expanded(
                    child: ListView(children: [
                  for (final item in [
                    for (final t in _tools)
                      (t.$1, t.$2, () => _open(context, t.$3)),
                    for (final r in races)
                      (
                        '${r.raceName} • ${r.circuit.circuitName}',
                        Icons.flag_outlined,
                        () => _showRace(context, r)
                      ),
                    for (final d in drivers)
                      (
                        '${d.driverName} • ${d.teamName} • ${_points(d.points)} pts',
                        Icons.sports_motorsports_outlined,
                        () => _open(context, const GridStandings())
                      )
                  ])
                    if (item.$1.toLowerCase().contains(query))
                      ListTile(
                          leading: Icon(item.$2),
                          title: Text(item.$1),
                          onTap: () {
                            Navigator.pop(sheet);
                            item.$3();
                          })
                ]))
              ]))));
}

Widget _classicLabel(Color accent, String label) => Row(children: [
      Container(width: 20, height: 3, color: accent),
      const SizedBox(width: 8),
      Flexible(child: _micro(label, 1.9))
    ]);

class _ClassicRace extends StatelessWidget {
  const _ClassicRace(this.r, this.hub);
  final Race? r;
  final VoidCallback hub;
  @override
  Widget build(BuildContext context) {
    final accent = _accent(context);
    final date = r?.raceDateTime?.toLocal();
    void races() => _open(context, const SeasonCalendar());
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            image: DecorationImage(
                image: AssetImage(_trackPhoto(r)), fit: BoxFit.cover)),
        child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                gradient: const LinearGradient(
                    colors: [Color(0xe50b0c0d), Color(0x66000000)])),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _classicLabel(accent, 'Next race'),
              const SizedBox(height: 9),
              _title(r?.raceName ?? 'Race calendar', 22),
              const SizedBox(height: 6),
              _micro(r?.circuit.circuitName ?? 'Season schedule', 1.8),
              const SizedBox(height: 15),
              if (date != null) _Countdown(date, boxed: true),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: _fit(Text(
                        date == null
                            ? 'All rounds'
                            : DateFormat('EEE d MMM • HH:mm').format(date),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)))),
                FilledButton.icon(
                    style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9))),
                    onPressed: r == null ? races : hub,
                    label: Text(r == null ? 'RACES' : 'RACE HUB'),
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward, size: 16))
              ])
            ])));
  }
}

class _ClassicDriver extends StatelessWidget {
  const _ClassicDriver(this.table);
  final StandingsProvider table;
  @override
  Widget build(BuildContext context) {
    final accent = _accent(context);
    final id =
        context.watch<FavoritesProvider>().favoriteDriverId ?? 'max_verstappen';
    final row =
        table.driverStandings.where((d) => d.driverId == id).firstOrNull;
    final d = context.watch<DriversProvider>().getDriverById(id);
    final full = row?.driverName ??
        d?.fullName ??
        (id == 'max_verstappen' ? 'Max Verstappen' : id.replaceAll('_', ' '));
    final team = row?.teamName ??
        d?.constructorName ??
        (id == 'max_verstappen' ? 'Red Bull' : '');
    final number = row?.driverNumber ??
        d?.permanentNumber ??
        (id == 'max_verstappen' ? '3' : '');
    final f2 = table.resultF2(id);
    Widget frame(Widget child, VoidCallback action) => Material(
        color: const Color(0xff1a1b1d),
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: Colors.white12),
            borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: action, child: child));
    return frame(
        SizedBox(
            height: 205,
            child: Stack(fit: StackFit.expand, children: [
              const DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [Color(0xff101113), Color(0xff191a1c)]))),
              Align(
                  alignment: const Alignment(.46, 0),
                  child: Transform(
                      transform: Matrix4.skewX(-.52),
                      alignment: Alignment.center,
                      child: Container(
                          width: 46,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                accent,
                                accent.withValues(alpha: .23)
                              ]))))),
              Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                      widthFactor: .51,
                      heightFactor: 1,
                      child: FittedBox(
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          child: ImageResolver.heroPortrait(id, full)))),
              Positioned(
                  left: 15,
                  top: 17,
                  bottom: 22,
                  right: 0,
                  child: FractionallySizedBox(
                      widthFactor: .53,
                      alignment: Alignment.centerLeft,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _classicLabel(accent, 'Featured driver'),
                            const Spacer(),
                            _title(full.replaceFirst(' ', '\n'), 26),
                            const SizedBox(height: 9),
                            _micro(team, 1.6),
                            const Spacer(),
                            _fit(Row(children: [
                              Text(number,
                                  style: TextStyle(
                                      fontSize: 31,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                      color: accent)),
                              const SizedBox(width: 8),
                              Text(
                                  f2 != null
                                      ? 'F2   P${f2.$1}\n${f2.$2} PTS'
                                      : row == null
                                          ? 'STANDINGS\nUNAVAILABLE'
                                          : 'P${row.position}   •   ${_points(row.points)} PTS\n${row.wins} WINS',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      height: 1.45))
                            ]))
                          ]))),
              const Positioned(
                  right: 26,
                  bottom: 28,
                  child: Icon(Icons.arrow_forward, color: Colors.white))
            ])),
        () => _pick(context));
  }
}
