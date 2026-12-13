import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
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
  const LauncherPublisher({super.key});
  @override
  State<LauncherPublisher> createState() => _LauncherPublisherState();
}

class _LauncherPublisherState extends State<LauncherPublisher> {
  final keys = <String, GlobalKey>{};
  Timer? debounce;
  int revision = 0;

  @override
  void dispose() {
    debounce?.cancel();
    super.dispose();
  }

  Future<void> publish(int version, List<String> names) async {
    await WidgetsBinding.instance.endOfFrame;
    final batch = <String, dynamic>{};
    for (final name in names) {
      if (!mounted || version != revision) return;
      final boundary = keys[name]?.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null || !boundary.attached || !boundary.hasSize) return;
      final image = await boundary.toImage(pixelRatio: 1.55);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (png != null) batch[name] = png.buffer.asUint8List();
    }
    if (!mounted || version != revision) return;
    try {
      await homeChannel.invokeMethod('publish', batch);
    } catch (error) {
      debugPrint('Widget refresh failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final layouts = context.watch<LayoutStore>();
    final design = context.watch<ProProvider>().isPro ? layouts.design : null;
    context.watch<DriversProvider>();
    context.watch<FavoritesProvider>();
    context.watch<NewsProvider>();
    context.watch<StandingsProvider>();
    Theme.of(context);
    final cards = {
      ...launcherPresets,
      if (design != null)
        for (int i = 0; i < design.count; i++)
          if (design.tiles.any((t) => t.board == i))
            'custom$i': LayoutBoard(design: design, index: i),
    };
    debounce?.cancel();
    final version = ++revision;
    debounce = Timer(const Duration(milliseconds: 900),
        () => publish(version, cards.keys.toList()));
    return ExcludeSemantics(
        child: IgnorePointer(
            child: MediaQuery.withNoTextScaling(
                child: Stack(children: [
      for (final entry in cards.entries)
        Positioned(
            left: 0,
            top: 0,
            width: 400,
            child: RepaintBoundary(
                key: keys.putIfAbsent(entry.key, () => GlobalKey()),
                child: entry.value))
    ]))));
  }
}
