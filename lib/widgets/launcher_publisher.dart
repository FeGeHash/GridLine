import 'team_driver_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/providers/races_provider.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/news_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/services/home_widget.dart';
import '../screens/widget_studio.dart';
import 'launcher_cards.dart';

/// Render independently of the visible tab and scroll position.
class LauncherPublisher extends StatefulWidget {
  static final publisher = GlobalKey<_LauncherPublisherState>();
  static Future<bool> prepare(String key) async {
    final state = publisher.currentState;
    if (state == null) return false;
    return state
        .prepare(key)
        .timeout(const Duration(seconds: 10), onTimeout: () => false);
  }

  const LauncherPublisher({super.key});
  @override
  State<LauncherPublisher> createState() => _LauncherPublisherState();
}

class _LauncherPublisherState extends State<LauncherPublisher>
    with WidgetsBindingObserver {
  int retries = 0;
  Completer<void>? pending;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {
        requested = {};
        sent = {};
      });
    }
  }

  Future<bool> prepare(String key) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !requested.containsKey(key)) return false;
    if (sent[key] != requested[key] && pending == null) {
      setState(() {
        requested = {};
      });
      await WidgetsBinding.instance.endOfFrame;
    }
    while (mounted && pending != null) {
      await pending!.future;
    }
    return mounted && sent[key] != null && sent[key] == requested[key];
  }

  final keys = <String, GlobalKey>{};
  Timer? debounce;
  int revision = 0;
  Map<String, Object> sent = {};
  Map<String, Object> requested = {};
  bool rendering = false;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    pending?.complete();
    debounce?.cancel();
    super.dispose();
  }

  Future<void> publish(int version, Map<String, Object> inputs) async {
    final batch = <String, dynamic>{};
    final accent = Theme.of(context).colorScheme.primary.toARGB32();
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getInt('widgetAccent') != accent)
      await prefs.setInt('widgetAccent', accent);
    try {
      await WidgetsBinding.instance.endOfFrame;
      for (final name in inputs.keys) {
        if (!mounted || version != revision) return;
        if (inputs[name] == sent[name]) continue;
        final boundary = keys[name]?.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
        if (boundary == null || !boundary.attached || !boundary.hasSize)
          throw StateError('Widget $name is not painted');
        final image = await boundary.toImage(pixelRatio: 1.55);
        try {
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          if (png == null) throw StateError('Cannot encode $name');
          batch[name] = png.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      }
      if (!mounted || version != revision) return;
      // Explicitly remove retired boards. Missing keys mean "unchanged".
      for (final key in [
        for (int i = 0; i < 4; i++) 'custom$i',
        for (final style in TeamCardStyle.values) style.key
      ]) {
        if (!inputs.containsKey(key) && (sent.isEmpty || sent.containsKey(key)))
          batch[key] = null;
      }
      if (batch.isNotEmpty) await homeChannel.invokeMethod('patch', batch);
      if (mounted && version == revision) sent = inputs;
    } catch (error) {
      debugPrint('Widget refresh failed: $error');
    } finally {
      if (mounted && version == revision) {
        if (!identical(sent, inputs) && retries++ < 2) {
          debounce = Timer(const Duration(milliseconds: 500),
              () => publish(version, inputs));
        } else {
          pending?.complete();
          pending = null;
          setState(() => rendering = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final premium = context.select<ProProvider, bool>(
        (p) => p.isFeatureAvailable(ProFeature.premiumWidgetDesigns));
    final design = context.select<ProProvider, bool>((p) => p.isPro)
        ? context.select<LayoutStore, WidgetDesign?>((p) => p.design)
        : null;
    final id =
        context.select<FavoritesProvider, String?>((p) => p.favoriteDriverId);
    final driver = context.select<DriversProvider, Object?>(
        (p) => p.getDriverById(id ?? 'max_verstappen'));
    final standings = context.select<StandingsProvider, Object>(
        (p) => (p.driverStandings, p.driversF2, p.career.totals));
    final teams = context
        .select<StandingsProvider, Object>((p) => p.constructorStandings);
    final color = Theme.of(context).colorScheme;
    final headline = design?.tiles.any((t) => t.metric == Metric.headline) ==
            true
        ? context
            .select<NewsProvider, String?>((p) => p.articles.firstOrNull?.title)
        : null;
    final calendar = context.watch<RacesProvider>();
    final schedule = (
      calendar.isLoading,
      calendar.races,
      calendar.upcomingRaces.firstOrNull
    );
    final inputs = <String, Object>{
      'driver': (id, driver, standings, color),
      if (premium)
        for (final style in TeamCardStyle.values)
          style.key: (id, driver, standings),
      'standings': (id, standings, color),
      'race': (color, schedule),
      'sessions': (color, schedule),
      if (design != null)
        for (int i = 0; i < design.count; i++)
          if (design.tiles.any((t) => t.board == i))
            'custom$i': (
              design,
              id,
              standings,
              teams,
              schedule,
              color,
              design.tiles
                      .any((t) => t.board == i && t.metric == Metric.headline)
                  ? headline
                  : null
            )
    };
    if (!mapEquals(requested, inputs)) {
      pending ??= Completer<void>();
      retries = 0;
      requested = inputs;
      final version = ++revision;
      debounce?.cancel();
      // Keep the first frame and animated theme changes free of capture work.
      rendering = false;
      debounce = Timer(const Duration(milliseconds: 350), () {
        if (!mounted || version != revision) return;
        setState(() => rendering = true);
        // Give asset images a chance to finish decoding before capture.
        debounce = Timer(
            const Duration(milliseconds: 550), () => publish(version, inputs));
      });
    }
    if (!rendering) return const SizedBox.shrink();
    final cards = {
      ...launcherPresets,
      if (premium)
        for (final style in TeamCardStyle.values)
          style.key: TeamDriverCard(style),
      if (design != null)
        for (int i = 0; i < design.count; i++)
          if (inputs.containsKey('custom$i'))
            'custom$i': LayoutBoard(design: design, index: i)
    };
    return ExcludeSemantics(
        child: IgnorePointer(
            child: MediaQuery.withNoTextScaling(
                child: Stack(children: [
      for (final entry in cards.entries)
        if (inputs[entry.key] != sent[entry.key])
          Positioned(
              left: 0,
              top: 0,
              width: entry.value is TeamDriverCard &&
                      (entry.value as TeamDriverCard).style.compact
                  ? 240
                  : 400,
              child: RepaintBoundary(
                  key: keys.putIfAbsent(entry.key, () => GlobalKey()),
                  child: entry.value))
    ]))));
  }
}
