import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/models/career_totals.dart';
import '../core/models/standing.dart';

import '../core/providers/drivers_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/theme/dashboard.dart';
import '../core/utils/image_resolver.dart';

enum TeamCardStyle {
  haloWide('haloWide', 'Halo', '4 × 2'),
  haloSquare('haloSquare', 'Halo', '2 × 2'),
  heritageWide('heritageWide', 'Heritage', '4 × 2'),
  heritageSquare('heritageSquare', 'Heritage', '2 × 2'),
  timingWide('timingWide', 'Timing', '4 × 2'),
  timingSquare('timingSquare', 'Timing', '2 × 2'),
  velocityWide('velocityWide', 'Velocity', '4 × 2'),
  velocitySquare('velocitySquare', 'Velocity', '2 × 2'),
  career('career', 'Career', '4 × 2'),
  apex('apexDriver', 'Apex', '4 × 2'),
  portrait('teamPortrait', 'Portrait', '2 × 2');

  const TeamCardStyle(this.key, this.title, this.size);
  final String key, title, size;
  bool get compact => size == '2 × 2';
  String get collection =>
      this == apex || this == portrait ? 'Original' : title;
}

Color teamCardColor(String id, String? constructor, String? team) =>
    constructorAccent(constructor) ??
    constructorAccent(team) ??
    (id == 'max_verstappen'
        ? constructorAccent('red_bull')!
        : const Color(0xff8795ae));

/// Render the same fixed-size artwork in the gallery and in the launcher publisher.
class TeamDriverCard extends StatelessWidget {
  const TeamDriverCard(this.style, {super.key});
  final TeamCardStyle style;

  @override
  Widget build(BuildContext context) {
    final id =
        context.watch<FavoritesProvider>().favoriteDriverId ?? 'max_verstappen';
    final standing = context
        .watch<StandingsProvider>()
        .driverStandings
        .where((d) => d.driverId == id)
        .firstOrNull;
    final f2 = context.watch<StandingsProvider>().resultF2(id);
    final ({int position, double points, int? wins})? row = standing != null
        ? (
            position: standing.position,
            points: standing.points,
            wins: standing.wins
          )
        : f2 == null
            ? null
            : (position: f2.$1, points: f2.$2.toDouble(), wins: null);
    final driver = context.watch<DriversProvider>().getDriverById(id);
    final max = id == 'max_verstappen';
    final full = standing?.driverName ??
        driver?.fullName ??
        (max ? 'Max Verstappen' : id.replaceAll('_', ' '));
    final constructor = standing?.constructorId ?? driver?.constructorId;
    final team = standing?.teamName ?? driver?.constructorName;
    final label = f2 != null
        ? 'F2 / $team'
        : constructor == 'red_bull'
            ? 'Red Bull Racing'
            : team ?? (max ? 'Red Bull Racing' : 'GridLine');
    final color = teamCardColor(id, constructor, team);
    final number = standing?.driverNumber ?? driver?.permanentNumber;
    final compact = style.compact;
    if (style.collection != 'Original') {
      return AspectRatio(
          aspectRatio: compact ? 1 : 2,
          child: FittedBox(
              child: SizedBox(
                  width: compact ? 200 : 400,
                  height: 200,
                  child: style == TeamCardStyle.career
                      ? _CareerCard(color, full, label, context.watch<StandingsProvider>().career.totals[id],
                          _portrait(id, full))
                      : _Artwork(style, color, full, label, number, row,
                          _portrait(id, full)))));
    }

    return AspectRatio(
        aspectRatio: compact ? 1 : 2,
        child: FittedBox(
            child: SizedBox(
                width: compact ? 200 : 400,
                height: 200,
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(fit: StackFit.expand, children: [
                      _TeamPaint(color, compact),
                      if (number != null)
                        Positioned(
                            top: compact ? -14 : -25,
                            right: compact ? 12 : 28,
                            child: Text(number,
                                style: TextStyle(
                                    foreground: Paint()
                                      ..style = PaintingStyle.stroke
                                      ..strokeWidth = 1.5
                                      ..color = Colors.white38,
                                    fontSize: compact ? 105 : 164,
                                    height: 1.15,
                                    fontFamily: 'Montserrat',
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.italic,
                                    letterSpacing: -8))),
                      Positioned(
                          right: compact ? -8 : 0,
                          top: compact ? 8 : 0,
                          width: compact ? 178 : 204,
                          height: compact ? 170 : 200,
                          child: _portrait(id, full)),
                      DecoratedBox(
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    compact
                                        ? const Color(0xf2081020)
                                        : Colors.black38
                                  ],
                                  stops: compact
                                      ? const [.44, .83]
                                      : const [.64, 1]))),
                      if (compact) ...[
                        Positioned(
                            left: 13,
                            top: 13,
                            child: Container(
                                decoration: BoxDecoration(
                                    color: const Color(0xdd0a1222),
                                    borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 7),
                                child: _display(
                                    row == null ? '–' : 'P${row.position}',
                                    17))),
                        Positioned(
                            bottom: 15,
                            left: 15,
                            right: 15,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _display(
                                      full.substring(full.indexOf(' ') + 1),
                                      21),
                                  const SizedBox(height: 5),
                                  _fit(Text(
                                      row == null
                                          ? label
                                          : f2 != null
                                              ? 'F2   /   ${f2.$2} PTS'
                                              : '${formatStandingPoints(row.points)} PTS   /   ${row.wins} ${row.wins == 1 ? "WIN" : "WINS"}',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.1,
                                          color: Colors.white)))
                                ]))
                      ] else
                        Positioned(
                            left: 20,
                            top: 19,
                            bottom: 18,
                            width: 213,
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    const Icon(Icons.star_rounded,
                                        size: 17, color: Color(0xffc2fc4c)),
                                    const SizedBox(width: 7),
                                    const Text('MY DRIVER',
                                        style: TextStyle(
                                            fontSize: 10,
                                            letterSpacing: 2,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white))
                                  ]),
                                  const Spacer(),
                                  SizedBox(
                                      height: 60,
                                      child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: _display(
                                              full.replaceFirst(' ', '\n'),
                                              28))),
                                  const SizedBox(height: 5),
                                  _fit(Text(label,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: Color(0xffd5e0f6)))),
                                  const Spacer(),
                                  if (row != null)
                                    _fit(Row(children: [
                                      _display('P${row.position}', 20),
                                      Container(
                                          height: 18,
                                          width: 1,
                                          color: Colors.white38,
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 12)),
                                      _display(
                                          formatStandingPoints(row.points), 20),
                                      _unit('PTS'),
                                      const SizedBox(width: 15),
                                      if (f2 != null)
                                        _display('F2', 18)
                                      else ...[
                                        _display('${row.wins}', 20),
                                        _unit(row.wins == 1 ? 'WIN' : 'WINS')
                                      ]
                                    ]))
                                  else
                                    _fit(const Text('Standings unavailable',
                                        style:
                                            TextStyle(color: Colors.white70)))
                                ])),
                    ])))));
  }

  Widget _portrait(String id, String full) => FittedBox(
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      child: Transform.scale(
          scale: id.startsWith('f2_')
              ? 1
              : id == 'leclerc'
                  ? 1
                  : 1.22,
          alignment: const Alignment(0, -.88),
          child: ImageResolver.heroPortrait(id, full)));

  Widget _fit(Widget child) => FittedBox(
      fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);
  Widget _display(String value, double size) => _fit(Text(value.toUpperCase(),
      style: TextStyle(
          fontFamily: 'Montserrat',
          fontSize: size,
          fontWeight: FontWeight.w800,
          letterSpacing: -size * .04,
          height: 1.02,
          color: Colors.white)));
  Widget _unit(String value) => Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(value,
          style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: Colors.white)));
}

class _TeamPaint extends StatelessWidget {
  const _TeamPaint(this.color, this.compact);
  final Color color;
  final bool compact;
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        DecoratedBox(
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin:
                        compact ? Alignment.bottomLeft : Alignment.centerLeft,
                    end: compact ? Alignment.topRight : Alignment.centerRight,
                    colors: [
              const Color(0xff101b31),
              Color.lerp(const Color(0xff12203b), color, .36)!,
              color
            ],
                    stops: const [
              0,
              .55,
              1
            ]))),
        for (int i = 0; i < 14; i++)
          Positioned(
              top: 0,
              bottom: 0,
              right: 10 + i * 13,
              child: Transform(
                  transform: Matrix4.skewX(-.52),
                  alignment: Alignment.center,
                  child: ColoredBox(
                      color: Colors.white.withValues(alpha: .21 - i * .014),
                      child: SizedBox(width: 8 - i * .5))))
      ]);
}

class _CareerCard extends StatelessWidget {
  const _CareerCard(this.color, this.name, this.team, this.totals, this.photo);
  final Color color;
  final String name, team;
  final CareerTotals? totals;
  final Widget photo;
  @override
  Widget build(BuildContext context) {
    final accent = Color.lerp(color, Colors.white, .28)!;
    final values = [
      totals?.wins,
      totals?.poles,
      totals?.podiums,
      totals?.starts
    ];
    Widget title(String text, double size, Color tint, {double tracking = 0}) =>
        FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(text,
                style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: size,
                    fontWeight: FontWeight.w800,
                    color: tint,
                    height: 1.04,
                    letterSpacing: tracking)));
    return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(fit: StackFit.expand, children: [
          DecoratedBox(
              decoration: BoxDecoration(
                  gradient: RadialGradient(
                      center: const Alignment(.63, -.26),
                      radius: .94,
                      colors: [
                color,
                Color.lerp(const Color(0xff141922), color, .48)!,
                const Color(0xff0a0e17)
              ]))),
          for (int i = 0; i < 5; i++)
            Positioned(
                right: 11 + i * 14,
                top: -18,
                width: 5,
                height: 202,
                child: Transform(
                    transform: Matrix4.skewX(-.42),
                    child: const ColoredBox(color: Colors.white12))),
          Positioned(top: 2, right: 1, width: 185, height: 192, child: photo),
          Positioned(
              left: 19,
              top: 15,
              width: 215,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.emoji_events_rounded, size: 17, color: accent),
                      const SizedBox(width: 7),
                      Flexible(
                          child: title('GRAND PRIX CAREER', 10, accent,
                              tracking: 1.5))
                    ]),
                    const SizedBox(height: 12),
                    title(name.split(' ').first.toUpperCase(), 19, Colors.white,
                        tracking: -.5),
                    title(name.substring(name.indexOf(' ') + 1).toUpperCase(),
                        29, Colors.white,
                        tracking: -1),
                    const SizedBox(height: 7),
                    title(team, 12, Colors.white70),
                  ])),
          Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              height: 65,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: const Color(0xf0121721),
                      border: Border.all(color: Colors.white24, width: .7),
                      borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    for (int i = 0; i < 4; i++) ...[
                      if (i > 0)
                        const SizedBox(
                            height: 31,
                            child: VerticalDivider(
                                width: 1, color: Colors.white24)),
                      Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                            title(
                                values[i]?.toString() ?? '–', 24, Colors.white,
                                tracking: -.8),
                            const SizedBox(height: 5),
                            title(
                                const ['WINS', 'POLES', 'PODIUMS', 'STARTS'][i],
                                9,
                                accent,
                                tracking: 1.1)
                          ]))
                    ]
                  ])))
        ]));
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork(this.style, this.team, this.full, this.label, this.number,
      this.row, this.photo);
  final TeamCardStyle style;
  final Color team;
  final String full, label;
  final String? number;
  final ({int position, double points, int? wins})? row;
  final Widget photo;
  static const ink = Color(0xff101521);
  static const paper = Color(0xfff6f1e4);
  Widget line(double x, double y, double width, String text, double size,
          {Color color = Colors.white,
          double spacing = 0,
          bool italic = false,
          FontWeight weight = FontWeight.w800}) =>
      Positioned(
          left: x,
          top: y,
          width: width,
          child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(text,
                  style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontSize: size,
                      height: 1.04,
                      letterSpacing: spacing,
                      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
                      fontWeight: weight,
                      color: color))));
  Widget block(double x, double y, double w, double h, Color c) => Positioned(
      left: x, top: y, width: w, height: h, child: ColoredBox(color: c));
  @override
  Widget build(BuildContext context) {
    final small = style.compact;

    final first = full.split(' ').first;
    final last = full.substring(full.indexOf(' ') + 1);
    final rank = row == null ? '–' : 'P${row!.position}';
    final pts = row == null ? '–' : formatStandingPoints(row!.points);
    final wins = row?.wins?.toString() ?? '–';
    final accent = Color.lerp(team, Colors.white, .2)!;
    final halo = style.title == 'Halo';
    final retro = style.title == 'Heritage';
    final timing = style.title == 'Timing';
    final name = last.toUpperCase();
    final num = number ?? '';
    return ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Stack(fit: StackFit.expand, children: [
          if (halo) ...[
            DecoratedBox(
                decoration: BoxDecoration(
                    gradient: RadialGradient(
                        center: Alignment.center,
                        radius: .85,
                        colors: [
                  Color.lerp(ink, team, .55)!,
                  const Color(0xff070910)
                ]))),
            Positioned(
                left: small ? 35 : 103,
                top: small ? 11 : 13,
                width: small ? 162 : 188,
                height: 188,
                child: photo),
            if (small)
              const DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xff060915)],
                          stops: [.48, .85]))),
            if (!small) ...[
              Positioned(
                  left: 20,
                  top: 19,
                  child: Icon(Icons.star_rounded, size: 16, color: accent)),
              line(41, 21, 110, 'FAVORITE DRIVER', 10, spacing: 1.1),
              line(19, 47, 92, num, 49, color: team, italic: true),
              line(21, 105, 125, first, 19),
              line(21, 127, 132, last, 20),
              line(21, 162, 115, label, 12, color: accent),
              block(285, 49, 2, 100, team),
              line(298, 44, 85, rank, 35, italic: true),
              line(299, 84, 86, 'POSITION', 9,
                  spacing: 1.5, color: Colors.white70),
              line(298, 114, 83, pts, 26),
              line(299, 145, 85, 'POINTS', 9,
                  spacing: 1.5, color: Colors.white70)
            ] else ...[
              line(16, 18, 59, num, 34, color: accent, italic: true),
              line(16, 136, 168, name, 19),
              line(17, 164, 168, '$rank    /    $pts PTS', 12,
                  color: accent, spacing: 1)
            ],
            CustomPaint(painter: _Rim(team))
          ] else if (retro) ...[
            const ColoredBox(color: Color(0xff19181b)),
            for (int i = 0; i < 4; i++)
              Positioned(
                  right: (small ? -54.0 : -10.0) + i * 13,
                  top: (small ? -14.0 : -6.0) + i * 13,
                  width: (small ? 238.0 : 218.0) - i * 26,
                  height: (small ? 238.0 : 218.0) - i * 26,
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == 3 ? team : null,
                          border: Border.all(
                              width: i == 2 ? 7 : 3,
                              color: i == 1 ? paper : team)))),
            Positioned(
                right: small ? -9 : 0,
                top: small ? 3 : 0,
                width: small ? 185 : 209,
                height: 200,
                child: photo),
            if (small)
              const DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xff151316)],
                          stops: [.47, .72]))),
            if (num.isNotEmpty)
              Positioned(
                  left: small ? 12 : 18,
                  top: small ? 13 : 15,
                  width: small ? 42 : 40,
                  height: small ? 42 : 40,
                  child: DecoratedBox(
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: paper),
                      child: Center(
                          child: Text(num,
                              style: const TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                  color: ink))))),
            if (small) ...[
              line(14, 132, 170, name, 23, color: paper, italic: true),
              line(15, 166, 168, '$rank    /    $pts PTS', 12,
                  color: paper, spacing: 1.2)
            ] else ...[
              line(69, 29, 148, label.toUpperCase(), 11,
                  color: paper, spacing: 1.4),
              line(18, 73, 170, first, 19,
                  color: paper, weight: FontWeight.w600),
              line(15, 94, 168, name, 35,
                  color: paper, italic: true, spacing: -1.1),
              for (int i = 0; i < 9; i++)
                for (int j = 0; j < 3; j++)
                  if ((i + j).isEven)
                    block(19 + i * 4, 144 + j * 4, 4, 4, paper),
              block(63, 149, 118, 2, team),
              line(
                  19,
                  167,
                  175,
                  '$rank   /   $pts PTS   /   $wins ${wins == "1" ? "WIN" : "WINS"}',
                  12,
                  color: paper,
                  spacing: .7)
            ]
          ] else if (timing) ...[
            DecoratedBox(
                decoration: BoxDecoration(
                    gradient: RadialGradient(
                        center: const Alignment(.65, -.45),
                        radius: 1.1,
                        colors: [
                  Color.lerp(ink, team, .8)!,
                  const Color(0xff101521),
                  const Color(0xff05070d)
                ]))),
            Positioned(
                right: small ? -22 : -5,
                top: small ? 1 : -2,
                width: small ? 164 : 192,
                height: 200,
                child: photo),
            Positioned(
                left: small ? 8 : 13,
                top: small ? 17 : 23,
                width: small ? 81 : 114,
                height: small ? 81 : 114,
                child: CustomPaint(
                    painter: _Dial(team),
                    child: Center(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(rank,
                          style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: small ? 22 : 31,
                              fontWeight: FontWeight.w900,
                              height: 1,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Text('RANK',
                          style: TextStyle(
                              fontFamily: 'Montserrat',
                              fontSize: small ? 7 : 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: accent))
                    ])))),
            if (!small) ...[
              line(139, 44, 74, pts, 24),
              line(140, 72, 78, 'POINTS', 9, color: accent, spacing: 1.4),
              line(139, 94, 70, wins, 21),
              line(140, 118, 76, wins == '1' ? 'WIN' : 'WINS', 9,
                  color: accent, spacing: 1.4)
            ] else ...[
              line(18, 102, 77, pts, 19),
              line(19, 124, 71, 'POINTS', 8, color: accent, spacing: 1.2)
            ],
            Positioned(
                left: 9,
                bottom: 9,
                right: 9,
                height: small ? 46 : 47,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: const Color(0xed101522),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: Colors.white24, width: .7)))),
            line(21, small ? 151 : 149, small ? 158 : 295,
                small ? name : full.toUpperCase(), small ? 16 : 19,
                spacing: -.4),
            line(22, small ? 172 : 173, small ? 157 : 265, label.toUpperCase(),
                9,
                color: accent, spacing: 1.5),
            if (!small && num.isNotEmpty)
              line(318, 156, 62, '#$num', 22, color: accent, italic: true),
          ] else ...[
            ColoredBox(color: team),
            for (int i = 0; i < (small ? 6 : 4); i++)
              Positioned(
                  left: (small ? 100.0 : 159.0) + i * 9,
                  top: 0,
                  bottom: 0,
                  width: i == 0 ? 300 : 3,
                  child: Transform(
                      transform: Matrix4.skewX(-.48),
                      alignment: Alignment.center,
                      child: ColoredBox(color: i == 0 ? ink : team))),
            Positioned(
                left: small ? 6 : 9,
                top: small ? 4 : 3,
                width: small ? 174 : 220,
                height: 210,
                child: photo),
            const DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xff080c16)],
                        stops: [.48, 1]))),
            if (!small) ...[
              line(252, 22, 123, num, 53, color: accent, italic: true),
              line(226, 86, 154, first.toUpperCase(), 17, italic: true),
              line(209, 107, 175, name, 26, italic: true),
              line(214, 153, 170, '$rank   /   $pts PTS', 14, spacing: 1.5)
            ] else ...[
              line(15, 134, 170, name, 23, italic: true),
              line(15, 165, 170, '$rank   /   $pts PTS', 13,
                  color: accent, spacing: 1)
            ]
          ]
        ]));
  }
}

class _Rim extends CustomPainter {
  const _Rim(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final rect =
        RRect.fromRectAndRadius(bounds.deflate(3), const Radius.circular(19));
    final glow = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          color,
          color,
          Colors.transparent,
          Colors.transparent,
          color,
          color
        ],
        stops: const [
          0,
          .09,
          .26,
          .74,
          .91,
          1
        ]).createShader(bounds);
    final pen = Paint()..style = PaintingStyle.stroke;
    canvas.drawRRect(
        rect,
        pen
          ..color = Colors.white24
          ..strokeWidth = 1);
    for (final blur in [10.0, 4.0]) {
      canvas.drawRRect(
          rect,
          pen
            ..color = Colors.white
            ..shader = glow
            ..strokeWidth = blur
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur));
    }
    canvas.drawRRect(
        rect,
        pen
          ..maskFilter = null
          ..strokeWidth = 2);
    canvas.drawRRect(
        rect,
        pen
          ..strokeWidth = .7
          ..shader = LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: const [
                Colors.white,
                Colors.transparent,
                Colors.transparent,
                Colors.white
              ],
              stops: const [
                0,
                .18,
                .82,
                1
              ]).createShader(bounds));
  }

  @override
  bool shouldRepaint(_Rim oldDelegate) => oldDelegate.color != color;
}

class _Dial extends CustomPainter {
  const _Dial(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final ring = Rect.fromCircle(center: Offset.zero, radius: r * .94);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = r * .045
      ..color = color;
    canvas.save();
    canvas.translate(r, r);
    canvas.drawCircle(Offset.zero, r, Paint()..color = const Color(0xdd070c15));
    canvas.drawArc(
        ring,
        2.38,
        4.66,
        false,
        pen
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
          ..strokeWidth = 6);
    canvas.drawArc(
        ring,
        2.38,
        4.66,
        false,
        pen
          ..maskFilter = null
          ..strokeWidth = 2);
    canvas.rotate(2.38);
    for (int i = 0; i <= 36; i++) {
      final major = i % 3 == 0;
      canvas.drawLine(
          Offset(r * .83, 0),
          Offset(r * (major ? .69 : .76), 0),
          pen
            ..color = major ? Colors.white : Colors.white38
            ..strokeWidth = major ? 1.7 : 1);
      canvas.rotate(4.66 / 36);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Dial oldDelegate) => oldDelegate.color != color;
}
