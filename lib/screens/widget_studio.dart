import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import '../core/services/home_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/standing.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/news_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/providers/races_provider.dart';
import '../core/providers/standings_provider.dart';
import '../core/utils/image_resolver.dart';
import 'paywall_screen.dart';

enum Metric {
  portrait,
  number,
  position,
  points,
  constructor,
  race,
  headline;

  String get label => switch (this) {
        Metric.constructor => 'Team rank',
        Metric.race => 'Countdown',
        _ => name[0].toUpperCase() + name.substring(1),
      };
}

class TileData {
  TileData(this.metric, this.board, this.x, this.y, this.width, [this.source]);
  final Metric metric;
  int board;
  double x, y, width;
  String? source;
  double get height => width * (metric == Metric.portrait ? 1.8 : .86);

  void place(double left, double top) {
    x = left.clamp(0.0, 1 - width);
    y = top.clamp(0.0, 1 - height);
  }

  List<Object?> toJson() => [metric.name, board, x, y, width, source];
  factory TileData.read(List row) => TileData(
      Metric.values.byName(row[0]),
      row[1],
      (row[2] as num).toDouble(),
      (row[3] as num).toDouble(),
      (row[4] as num).toDouble(),
      row[5]);
}

class WidgetDesign {
  List<TileData> tiles = [
    TileData(Metric.portrait, 0, .24, .1, .49),
    TileData(Metric.number, 0, .01, .28, .26),
    TileData(Metric.points, 0, .71, .3, .28),
    TileData(Metric.position, 1, .02, .3, .28),
    TileData(Metric.race, 1, .38, .25, .56),
  ];
  int? accent;
  int background = 0xff08080b;
  double opacity = 1;
  bool glow = true;
  int home = 0;

  Map<String, dynamic> toJson() => {
        'tiles': tiles,
        'accent': accent,
        'background': background,
        'opacity': opacity,
        'glow': glow,
        'home': home
      };
  WidgetDesign();
  WidgetDesign.read(Map data) {
    tiles = [for (final row in data['tiles']) TileData.read(row)];
    accent = data['accent'];
    background = data['background'];
    opacity = (data['opacity'] as num).toDouble();
    glow = data['glow'];
    home = data['home'];
  }
}

class LayoutStore extends ChangeNotifier {
  static const key = 'gridline.layouts.v1';
  final Map<String, WidgetDesign> layouts = {};
  String? active;
  WidgetDesign? get design => layouts[active];
  bool ready = false;
  bool saving = false;

  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw != null) {
      final data = jsonDecode(raw);
      for (final entry in (data['layouts'] as Map).entries) {
        layouts[entry.key] = WidgetDesign.read(entry.value);
      }
      active = data['active'];
    }
    ready = true;
    notifyListeners();
  }

  Future<void> save(String? name, [WidgetDesign? draft]) async {
    if (saving || !ready) return;
    saving = true;
    try {
      final next = {
        ...layouts,
        if (name != null && draft != null)
          name: WidgetDesign.read(jsonDecode(jsonEncode(draft)))
      };
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(
          key, jsonEncode({'active': name, 'layouts': next})))
        throw StateError('Save failed');
      layouts.addAll(next);
      active = name;
      if (name == null) await clearHomeWidget();
      notifyListeners();
    } finally {
      saving = false;
    }
  }
}

class WidgetStudio extends StatefulWidget {
  const WidgetStudio({super.key});
  @override
  State<WidgetStudio> createState() => _WidgetStudioState();
}

class _WidgetStudioState extends State<WidgetStudio> {
  late final store = context.read<LayoutStore>();
  late WidgetDesign draft =
      WidgetDesign.read(jsonDecode(jsonEncode(store.design ?? WidgetDesign())));
  late final name = TextEditingController(text: store.active ?? 'My grid');
  TileData? selected;
  int board = 0;
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> commit(bool reset) async {
    if (busy || !context.read<ProProvider>().isPro) return;
    final label = name.text.trim();
    if (!reset &&
        (label.isEmpty || !draft.tiles.any((t) => t.board == draft.home))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('Name the layout and add an item to the home widget.')));
      return;
    }
    setState(() => busy = true);
    try {
      await store.save(reset ? null : label, draft);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Layout could not be saved. Try again.')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<ProProvider>().isPro) return const PaywallScreen();
    final tile = selected;
    final standings = context.watch<StandingsProvider>();
    final sources = tile?.metric == Metric.constructor
        ? {
            for (final t in standings.constructorStandings)
              t.constructorId: t.constructorName
          }
        : {for (final d in standings.driverStandings) d.driverId: d.driverName};
    return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(title: const Text('Widget studio'), actions: [
          TextButton(
              onPressed: busy ? null : () => commit(false),
              child: const Text('Save')),
        ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child:
                        ListView(padding: const EdgeInsets.all(14), children: [
                      Row(children: [
                        Expanded(
                            child: TextField(
                                controller: name,
                                decoration: const InputDecoration(
                                    labelText: 'Layout name'))),
                        if (store.layouts.isNotEmpty)
                          PopupMenuButton<String>(
                              tooltip: 'Load layout',
                              icon: const Icon(Icons.folder_open),
                              itemBuilder: (_) => [
                                    for (final label in store.layouts.keys)
                                      PopupMenuItem(
                                          value: label, child: Text(label))
                                  ],
                              onSelected: (label) => setState(() {
                                    name.text = label;
                                    draft = WidgetDesign.read(jsonDecode(
                                        jsonEncode(store.layouts[label])));
                                    selected = null;
                                    board = draft.home;
                                  })),
                      ]),
                      const SizedBox(height: 10),
                      const Text(
                          'Drag items between widgets. Tap an item to resize or remove it.'),
                      for (int index = 0; index < 2; index++) ...[
                        Row(children: [
                          TextButton(
                              onPressed: () => setState(() {
                                    board = index;
                                    selected = null;
                                  }),
                              child: Text('Widget ${index + 1}',
                                  style: TextStyle(
                                      color: board == index
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : Colors.white70))),
                          const Spacer(),
                          ChoiceChip(
                              checkmarkColor: Colors.white,
                              labelStyle: const TextStyle(color: Colors.white),
                              selectedColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: .28),
                              label: const Text('Home screen'),
                              selected: draft.home == index,
                              onSelected: (_) =>
                                  setState(() => draft.home = index)),
                        ]),
                        LayoutBoard(
                            design: draft,
                            index: index,
                            selected: tile,
                            onSelect: (item) => setState(() {
                                  selected = item;
                                  board = index;
                                })),
                      ],
                      const SizedBox(height: 12),
                      Text('Add to widget ${board + 1}'),
                      Wrap(spacing: 6, children: [
                        for (final metric in Metric.values)
                          ActionChip(
                              label: Text(metric.label),
                              avatar: const Icon(Icons.add, size: 15),
                              onPressed: () => setState(() {
                                    final item = TileData(
                                        metric,
                                        board,
                                        .1,
                                        .12,
                                        metric == Metric.headline ? .6 : .36);
                                    draft.tiles.add(item);
                                    selected = item;
                                  }))
                      ]),
                      if (tile != null) ...[
                        Row(children: [
                          Text(tile.metric.label),
                          Expanded(
                              child: Slider(
                                  min: .18,
                                  max: tile.metric == Metric.portrait
                                      ? .55
                                      : .95,
                                  value: tile.width,
                                  onChanged: (v) => setState(() {
                                        tile.width = v;
                                        tile.place(tile.x, tile.y);
                                      }))),
                          IconButton(
                              tooltip: 'Remove',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() {
                                    draft.tiles.remove(tile);
                                    selected = null;
                                  }))
                        ]),
                        if (tile.metric != Metric.race &&
                            tile.metric != Metric.headline)
                          DropdownButton<String>(
                              isExpanded: true,
                              value: sources.containsKey(tile.source)
                                  ? tile.source
                                  : '',
                              items: [
                                DropdownMenuItem(
                                    value: '',
                                    child: Text(
                                        tile.metric == Metric.constructor
                                            ? 'Favorite driver’s team'
                                            : 'Favorite driver')),
                                for (final entry in sources.entries)
                                  DropdownMenuItem(
                                      value: entry.key,
                                      child: Text(entry.value))
                              ],
                              onChanged: (id) => setState(
                                  () => tile.source = id == '' ? null : id)),
                      ],
                      const Divider(),
                      const Text('Accent'),
                      Wrap(spacing: 6, children: [
                        for (final value in <int?>[
                          null,
                          0xffef192a,
                          0xffff8700,
                          0xff00d2be,
                          0xff4779ff,
                          0xffcf8aff,
                          0xffffffff
                        ])
                          ChoiceChip(
                              checkmarkColor: Colors.white,
                              labelStyle: const TextStyle(color: Colors.white),
                              selectedColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: .28),
                              label: value == null
                                  ? const Text('Team')
                                  : CircleAvatar(
                                      radius: 10,
                                      backgroundColor: Color(value)),
                              selected: draft.accent == value,
                              onSelected: (_) =>
                                  setState(() => draft.accent = value))
                      ]),
                      const Text('Background'),
                      Wrap(spacing: 6, children: [
                        for (final color in [
                          0xff08080b,
                          0xff112038,
                          0xff301620,
                          0xff10312a
                        ])
                          ChoiceChip(
                              checkmarkColor: Colors.white,
                              labelStyle: const TextStyle(color: Colors.white),
                              selectedColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: .28),
                              label: CircleAvatar(
                                  radius: 12, backgroundColor: Color(color)),
                              selected: draft.background == color,
                              onSelected: (_) =>
                                  setState(() => draft.background = color))
                      ]),
                      Row(children: [
                        const Text('Opacity'),
                        Expanded(
                            child: Slider(
                                value: draft.opacity,
                                onChanged: (v) =>
                                    setState(() => draft.opacity = v)))
                      ]),
                      SwitchListTile(
                          title: const Text('Edge glow'),
                          value: draft.glow,
                          onChanged: (v) => setState(() => draft.glow = v)),
                      TextButton(
                          onPressed: busy ? null : () => commit(true),
                          child: const Text('Restore default dashboard')),
                    ])))));
  }
}

class LayoutBoard extends StatelessWidget {
  const LayoutBoard(
      {super.key,
      required this.design,
      required this.index,
      this.selected,
      this.onSelect});
  final WidgetDesign design;
  final int index;
  final TileData? selected;
  final ValueChanged<TileData?>? onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = design.accent == null
        ? Theme.of(context).colorScheme.primary
        : Color(design.accent!);
    return AspectRatio(
        aspectRatio: 2,
        child: LayoutBuilder(builder: (context, box) {
          final size = box.biggest;
          Widget item(TileData tile) {
            final content = SizedBox(
                width: size.width * tile.width,
                height: size.height * tile.height,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        border: tile == selected
                            ? Border.all(color: accent)
                            : null),
                    child: _MetricView(tile: tile, accent: accent)));
            if (onSelect == null) return content;
            return GestureDetector(
                onTap: () => onSelect!(tile),
                child: Draggable<TileData>(
                    data: tile,
                    feedback: Material(
                        type: MaterialType.transparency, child: content),
                    childWhenDragging: Opacity(opacity: .25, child: content),
                    child: content));
          }

          final panel = Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: accent.withValues(alpha: .68)),
                  color: Color(design.background)
                      .withValues(alpha: design.opacity),
                  gradient: design.glow
                      ? RadialGradient(
                          center: Alignment.bottomLeft,
                          radius: 1.6,
                          colors: [
                              Color.alphaBlend(accent.withValues(alpha: .26),
                                      Color(design.background))
                                  .withValues(alpha: design.opacity),
                              Color(design.background)
                                  .withValues(alpha: design.opacity)
                            ])
                      : null,
                  boxShadow: design.glow
                      ? [
                          BoxShadow(
                              color: accent.withValues(alpha: .23),
                              blurRadius: 12)
                        ]
                      : null),
              child: Stack(fit: StackFit.expand, children: [
                if (onSelect != null)
                  GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect!(null)),
                for (final tile in design.tiles.where((t) => t.board == index))
                  Positioned(
                      left: size.width * tile.x,
                      top: size.height * tile.y,
                      child: item(tile)),
              ]));
          if (onSelect == null) return panel;
          return DragTarget<TileData>(
              onAcceptWithDetails: (event) {
                final local = (context.findRenderObject() as RenderBox)
                    .globalToLocal(event.offset);
                final tile = event.data;
                tile.board = index;
                tile.place(local.dx / size.width, local.dy / size.height);
                onSelect!(tile);
              },
              builder: (_, __, ___) => panel);
        }));
  }
}

class _MetricView extends StatelessWidget {
  const _MetricView({required this.tile, required this.accent});
  final TileData tile;
  final Color accent;
  @override
  Widget build(BuildContext context) {
    final standings = context.watch<StandingsProvider>();
    final favorite = context.watch<FavoritesProvider>().favoriteDriverId;
    final id =
        tile.metric == Metric.constructor ? favorite : tile.source ?? favorite;
    final driver =
        standings.driverStandings.where((d) => d.driverId == id).firstOrNull;
    final label = driver?.driverName ?? 'Select driver';
    Widget stat(String title, String value) => FittedBox(
        fit: BoxFit.contain,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(value,
              style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 30,
                  fontStyle: FontStyle.italic)),
          Text(title,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ]));
    switch (tile.metric) {
      case Metric.portrait:
        return driver == null
            ? const Icon(Icons.person_outline)
            : FittedBox(
                fit: BoxFit.contain,
                child: ImageResolver.heroPortrait(driver.driverId, label));
      case Metric.number:
        return stat(label, driver?.driverNumber ?? '–');
      case Metric.position:
        return stat(
            label, driver == null ? '–' : ordinalPosition(driver.position));
      case Metric.points:
        return stat(
            label,
            driver == null
                ? '–'
                : '${formatStandingPoints(driver.points)} pts');
      case Metric.constructor:
        final team = standings.constructorStandings
            .where((t) =>
                t.constructorId == (tile.source ?? driver?.constructorId))
            .firstOrNull;
        return stat(team?.constructorName ?? 'Team',
            team == null ? '–' : ordinalPosition(team.position));
      case Metric.headline:
        final article = context.watch<NewsProvider>().articles.firstOrNull;
        return Center(
            child: Text(article?.title ?? 'News unavailable',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)));
      case Metric.race:
        final race = context.watch<RacesProvider>().nextRace;
        final remaining = race?.raceDateTime?.difference(DateTime.now());
        if (remaining == null || remaining.isNegative)
          return stat('Next race', 'End of season');
        return stat(
            race!.raceName, '${remaining.inDays}d ${remaining.inHours % 24}h');
    }
  }
}

class CustomDashboard extends StatefulWidget {
  const CustomDashboard({super.key, required this.design});
  final WidgetDesign design;
  @override
  State<CustomDashboard> createState() => _CustomDashboardState();
}

class _CustomDashboardState extends State<CustomDashboard> {
  final boundary = GlobalKey();
  Timer? timer;
  Timer? refresh;
  @override
  void initState() {
    super.initState();
    refresh =
        Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer?.cancel();
    refresh?.cancel();
    super.dispose();
  }

  Future<void> publish() async {
    final box =
        boundary.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (box == null || !box.attached || !box.hasSize) return;
    final image = await box.toImage(pixelRatio: 640 / box.size.width);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (mounted &&
        bytes != null &&
        context.read<ProProvider>().isPro &&
        context.read<LayoutStore>().design == widget.design) {
      await homeChannel.invokeMethod('publish', bytes.buffer.asUint8List());
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<StandingsProvider>();
    context.watch<FavoritesProvider>();
    context.watch<NewsProvider>();
    context.watch<RacesProvider>();
    if (androidHome) {
      timer?.cancel();
      timer = Timer(const Duration(milliseconds: 800), publish);
    }
    return Column(children: [
      for (int i = 0; i < 2; i++)
        if (widget.design.tiles.any((t) => t.board == i))
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: RepaintBoundary(
                  key: widget.design.home == i ? boundary : null,
                  child: LayoutBoard(design: widget.design, index: i))),
    ]);
  }
}
