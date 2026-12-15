import 'appearance.dart';
import 'pro_gallery.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/championship_card.dart';
import '../widgets/favorite_driver_card.dart';
import 'alerts_screen.dart';
import 'calendar_screen.dart';
import 'news_screen.dart';
import 'pit_wall.dart';
import 'records_screen.dart';
import 'settings_screen.dart';
import 'widgets_screen.dart';

class FreeTour extends StatefulWidget {
  const FreeTour({super.key});
  static const seenKey = 'gridline.freeTour.v1';
  static Future<void> showOnce(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    if (context.mounted &&
        prefs.getBool(seenKey) != true &&
        ModalRoute.isCurrentOf(context) == true) {
      await open(context);
    }
  }

  static Future<void> open(BuildContext context) async {
    final motion = !MediaQuery.disableAnimationsOf(context);
    final finished = await Navigator.of(context).push<bool>(
        PageRouteBuilder<bool>(
            transitionDuration:
                motion ? const Duration(milliseconds: 380) : Duration.zero,
            reverseTransitionDuration:
                motion ? const Duration(milliseconds: 260) : Duration.zero,
            pageBuilder: (_, a, b) => const FreeTour(),
            transitionsBuilder: (_, a, b, child) => FadeTransition(
                opacity: a,
                child: ScaleTransition(
                    scale: Tween(begin: .94, end: 1.0).animate(
                        CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                    child: child))));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(seenKey, true);
    if (finished == true && context.mounted) {
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const ProGallery()));
    }
  }

  @override
  State<FreeTour> createState() => _FreeTourState();
}

class _FreeTourState extends State<FreeTour> {
  static const hints = [
    'Pick your driver, team and colors, then explore GridLine.',
    'Choose a driver to follow on your dashboard.',
    'Pick your favorite team. It can be different from your driver’s team.',
    'Follow your team’s colors or choose a fixed color.',
    'Main shows your driver and the top five. Open Daily quiz there to earn points toward Pro.',
    'Open Records on Main to find shared records and see who broke them in History.',
    'Bookmark a race to keep it in Saved. Tap the race for local session times.',
    'Try a pit strategy, simulate the standings or save your predictions on Pit Wall.',
    'Tap Add to home screen under a widget, then confirm in Android.',
    'Tap the bookmark on a story to save it. The bookmark count opens your reading list.',
    'The bell on Main opens driver alerts. Turn them on here if you want notifications.'
  ];
  int index = 0;
  bool reverse = false;
  void go(int next) {
    FocusScope.of(context).unfocus();
    if (next >= hints.length || next < 0) {
      Navigator.pop(context, next >= hints.length);
      return;
    }
    setState(() {
      reverse = next < index;
      index = next;
    });
  }

  Widget page(int i) => switch (i) {
        0 => const _Welcome(),
        1 => DriverPicker(onPicked: () {
            if (index == 1) go(2);
          }),
        2 => TeamPicker(onPicked: () {
            if (index == 2) go(3);
          }),
        3 => ListView(
            padding: const EdgeInsets.all(10),
            children: const [AppearanceSelector()]),
        4 => ListView(children: const [
            SizedBox(height: 12),
            FavoriteDriverCard(),
            ChampionshipCard()
          ]),
        5 => const RecordsScreen(inTour: true),
        6 => const SeasonCalendar(inTour: true),
        7 => const PitWall(inTour: true),
        8 => const WidgetsScreen(inTour: true),
        9 => const NewsScreen(inTour: true),
        _ => const DriverAlerts(inTour: true),
      };
  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final duration = motion ? const Duration(milliseconds: 400) : Duration.zero;
    final last = index == hints.length - 1;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
        canPop: index == 0,
        onPopInvokedWithResult: (popped, result) {
          if (!popped && index > 0) go(index - 1);
        },
        child: Scaffold(
            backgroundColor: Colors.black,
            body: SafeArea(
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Column(children: [
                          Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(children: [
                                if (index > 0)
                                  IconButton(
                                      tooltip: 'Previous step',
                                      onPressed: () => go(index - 1),
                                      icon:
                                          const Icon(Icons.arrow_back_rounded)),
                                const SizedBox(width: 6),
                                Expanded(
                                    child: Text(
                                        index == 0
                                            ? 'WELCOME'
                                            : 'FREE TOUR   /   $index OF ${hints.length - 1}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.6,
                                            fontSize: 12))),
                                TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Skip tour'))
                              ])),
                          TweenAnimationBuilder<double>(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              tween: Tween(
                                  begin: 0, end: index / (hints.length - 1)),
                              builder: (_, v, child) => LinearProgressIndicator(
                                  minHeight: 3,
                                  value: v,
                                  backgroundColor: Colors.white12,
                                  color: accent)),
                          Expanded(
                              child: ClipRect(
                                  child: AnimatedSwitcher(
                                      duration: duration,
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      layoutBuilder: (current, previous) =>
                                          Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                for (final w in previous)
                                                  IgnorePointer(
                                                      child: ExcludeSemantics(
                                                          child: w)),
                                                if (current != null) current
                                              ]),
                                      transitionBuilder: (child, animation) =>
                                          AnimatedBuilder(
                                              animation: animation,
                                              child: child,
                                              builder: (_, view) {
                                                final entering =
                                                    animation.status !=
                                                        AnimationStatus.reverse;
                                                final dir =
                                                    (reverse ? -1.0 : 1.0) *
                                                        (entering ? 1 : -.35);
                                                return Opacity(
                                                    opacity: animation.value,
                                                    child: FractionalTranslation(
                                                        translation: Offset(
                                                            dir *
                                                                (1 -
                                                                    animation
                                                                        .value),
                                                            0),
                                                        child: Transform.scale(
                                                            scale: .96 +
                                                                .04 *
                                                                    animation
                                                                        .value,
                                                            child: view)));
                                              }),
                                      child: KeyedSubtree(
                                          key: ValueKey(index),
                                          child: page(index))))),
                          if (!keyboard)
                            Container(
                                decoration: BoxDecoration(
                                    color: const Color(0xff111217),
                                    border: Border(
                                        top: BorderSide(
                                            color:
                                                accent.withValues(alpha: .5)))),
                                padding:
                                    const EdgeInsets.fromLTRB(18, 12, 18, 14),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      ConstrainedBox(
                                          constraints: BoxConstraints(
                                              maxHeight:
                                                  MediaQuery.sizeOf(context)
                                                          .height *
                                                      .16),
                                          child: SingleChildScrollView(
                                              key: ValueKey(index),
                                              child: Semantics(
                                                  liveRegion: true,
                                                  child: Text(hints[index],
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          height: 1.35))))),
                                      const SizedBox(height: 10),
                                      FilledButton.icon(
                                          style: FilledButton.styleFrom(
                                              minimumSize: const Size(0, 44),
                                              backgroundColor: accent,
                                              foregroundColor: ThemeData
                                                          .estimateBrightnessForColor(
                                                              accent) ==
                                                      Brightness.light
                                                  ? Colors.black
                                                  : Colors.white),
                                          onPressed: () => go(index + 1),
                                          icon: Icon(last
                                              ? Icons.flag_rounded
                                              : Icons.arrow_forward_rounded),
                                          label: Text(switch (index) {
                                            0 => 'Choose my driver',
                                            1 || 2 => 'Choose later',
                                            _ => last ? 'Finish tour' : 'Next'
                                          }))
                                    ]))
                        ]))))));
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();
  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
        builder: (_, box) => TweenAnimationBuilder<double>(
            duration:
                reduced ? Duration.zero : const Duration(milliseconds: 950),
            curve: Curves.easeOutCubic,
            tween: Tween(begin: reduced ? 1 : 0, end: 1),
            builder: (_, v, child) => Stack(fit: StackFit.expand, children: [
                  DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: RadialGradient(
                              center: const Alignment(0, .1),
                              radius: .85,
                              colors: [
                        accent.withValues(alpha: .58),
                        Colors.black
                      ]))),
                  for (final left in [true, false])
                    Positioned(
                        top: box.maxHeight * .22,
                        bottom: 0,
                        left: left ? -box.maxWidth * .15 : null,
                        right: left ? null : -box.maxWidth * .15,
                        width: box.maxWidth * .8,
                        child: FractionalTranslation(
                            translation:
                                Offset((left ? -1 : 1) * (1 - v) * .8, 0),
                            child: Image.asset(
                                'assets/images/duels/${left ? "hamilton_left" : "norris_right"}.webp',
                                fit: BoxFit.contain,
                                alignment: Alignment.bottomCenter,
                                excludeFromSemantics: true))),
                  const DecoratedBox(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black],
                              stops: [.72, 1]))),
                  Align(
                      alignment: const Alignment(0, -.8),
                      child: FractionallySizedBox(
                          widthFactor: .78,
                          child: Opacity(
                              opacity: v,
                              child: Stack(children: [
                                Image.asset('assets/images/wordmark_grid.png',
                                    width: box.maxWidth,
                                    excludeFromSemantics: true),
                                Image.asset('assets/images/wordmark_line.png',
                                    width: box.maxWidth,
                                    color: accent,
                                    excludeFromSemantics: true)
                              ])))),
                  if (box.maxHeight > box.maxWidth * 1.35)
                    Positioned(
                        top: box.maxHeight * .22,
                        left: 16,
                        right: 16,
                        height: box.maxHeight * .17,
                        child: Opacity(
                            opacity: v * v,
                            child: Transform.translate(
                                offset: Offset(0, 22 * (1 - v)),
                                child: const FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text('Who’s your\nfavorite driver?',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                            height: 1.04,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 38,
                                            letterSpacing: -1)))))),
                  const Align(
                      alignment: Alignment(0, .86),
                      child: FittedBox(
                          child: Text('YOUR RACE. YOUR GRID.',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2))))
                ])));
  }
}
