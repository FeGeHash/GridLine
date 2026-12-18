import 'package:intl/intl.dart';
import '../widgets/pin_button.dart';
import '../core/providers/races_provider.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

import '../core/services/home_widget.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/models/standing.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/news_provider.dart';
import '../core/providers/pro_provider.dart';
import '../core/models/roster.dart';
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
        Metric.race => 'Next race',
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
  final images = <String, String>{};
  ImageProvider? backdrop(int index) {
    final source = images['$index'];
    if (source == null || source == 'clear') return null;
    if (source.startsWith('teams/') ||
        const ['ring.png', 'monaco.webp'].contains(source))
      return AssetImage('assets/images/$source');
    return MemoryImage(base64Decode(source));
  }

  int background = 0xff08080b;
  double opacity = 1;
  bool glow = true;
  int home = 0;
  int count = 2;

  Map<String, dynamic> toJson() => {
        'tiles': tiles,
        'accent': accent,
        'background': background,
        'images': images,
        'opacity': opacity,
        'glow': glow,
        'count': count,
        'home': home
      };
  WidgetDesign();
  WidgetDesign.read(Map data) {
    tiles = [for (final row in data['tiles']) TileData.read(row)];
    accent = data['accent'];
    background = data['background'];
    images.addAll(Map<String, String>.from(data['images'] ?? {}));
    opacity = (data['opacity'] as num).toDouble();
    glow = data['glow'];
    home = data['home'] ?? 0;
    count = data['count'] ?? 2;
    // Keep the previously published board in Android's original slot.
    if (!data.containsKey('count') && data['home'] == 1) {
      for (final tile in tiles) {
        tile.board = 1 - tile.board;
      }
      home = 0;
    }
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

  Future<void> save(String? name, [WidgetDesign? draft, String? remove]) async {
    if (saving || !ready) return;
    saving = true;
    try {
      final next = {
        ...layouts,
        if (name != null && draft != null)
          name: WidgetDesign.read(jsonDecode(jsonEncode(draft)))
      };
      next.remove(remove);
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setString(
          key, jsonEncode({'active': name, 'layouts': next})))
        throw StateError('Save failed');
      layouts
        ..clear()
        ..addAll(next);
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
  final history = <String>[];
  Future<void> choosePhoto() async {
    final index = board;
    try {
      final file = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 1200,
          maxHeight: 1200,
          imageQuality: 84);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 2500000) throw const FormatException();
      final decoded = await decodeImageFromList(bytes);
      decoded.dispose();
      if (mounted && index < draft.count)
        setState(() {
          remember();
          draft.images['$index'] = base64Encode(bytes);
        });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not open that photo. Try a smaller JPEG or PNG.')));
    }
  }

  void remember() {
    if (history.length == 25) history.removeAt(0);
    history.add(jsonEncode(draft));
  }

  Future<void> deleteLayout(String label) async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text('Delete $label?'),
                content: const Text(
                    'This removes the saved layout and clears its active home widgets.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Delete'))
                ]));
    if (confirmed != true || !mounted) return;
    setState(() => busy = true);
    try {
      await store.save(
          store.active == label ? null : store.active, null, label);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not delete layout.')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> addItem(int index) async {
    final metric = await showModalBottomSheet<Metric>(
        context: context,
        useSafeArea: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
                child: ListView(shrinkWrap: true, children: [
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Text('Add to widget ${index + 1}',
                      style: Theme.of(context).textTheme.titleLarge)),
              for (final metric in Metric.values)
                ListTile(
                    leading: Icon(
                        const [
                          Icons.person,
                          Icons.tag,
                          Icons.emoji_events_outlined,
                          Icons.scoreboard_outlined,
                          Icons.groups,
                          Icons.timer_outlined,
                          Icons.newspaper
                        ][metric.index],
                        color: Theme.of(context).colorScheme.primary),
                    title: Text(metric.label),
                    trailing: const Icon(Icons.add),
                    onTap: () => Navigator.pop(context, metric))
            ])));
    if (metric == null || !mounted) return;
    setState(() {
      remember();
      board = index;
      final item = TileData(
          metric, index, .05, .05, metric == Metric.headline ? .60 : .32);
      double best = double.infinity;
      for (int y = 1; y < 20; y++) {
        for (int x = 1; x < 20; x++) {
          final candidate =
              Rect.fromLTWH(x / 20, y / 20, item.width, item.height);
          if (candidate.right > 1 || candidate.bottom > 1) continue;
          double overlap = 0;
          for (final old in draft.tiles.where((e) => e.board == index)) {
            final area = candidate
                .intersect(Rect.fromLTWH(old.x, old.y, old.width, old.height));
            if (!area.isEmpty) overlap += area.width * area.height;
          }
          if (overlap < best) {
            best = overlap;
            item.place(candidate.left, candidate.top);
          }
        }
      }
      draft.tiles.add(item);
      selected = item;
    });
  }

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> commit(bool reset) async {
    if (busy || !context.read<ProProvider>().isPro) return;
    final label = name.text.trim();
    if (!reset && (label.isEmpty || draft.tiles.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Name the layout and add at least one item.')));
      return;
    }
    draft.home = 0;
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
        : {
            for (final d in standings.driverStandings) d.driverId: d.driverName,
            for (final id in {
              ...reserveRoster.keys,
              ...testRoster.keys,
              ...f2Roster.keys
            })
              id: rosterDriver(id)!.fullName
          };
    return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            title: const FittedBox(child: Text('Widget studio')),
            actions: [
              IconButton(
                  tooltip: 'Undo edit',
                  icon: const Icon(Icons.undo),
                  onPressed: history.isEmpty
                      ? null
                      : () => setState(() {
                            draft = WidgetDesign.read(
                                jsonDecode(history.removeLast()));
                            selected = null;
                            board = 0;
                          })),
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
                        ValueListenableBuilder<TextEditingValue>(
                            valueListenable: name,
                            builder: (_, v, child) =>
                                store.layouts.containsKey(v.text.trim())
                                    ? IconButton(
                                        tooltip: 'Delete saved layout',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: busy
                                            ? null
                                            : () => deleteLayout(v.text.trim()))
                                    : const SizedBox.shrink()),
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
                                    history.clear();
                                    name.text = label;
                                    draft = WidgetDesign.read(jsonDecode(
                                        jsonEncode(store.layouts[label])));
                                    selected = null;
                                    board = draft.home;
                                  })),
                      ]),
                      const SizedBox(height: 10),
                      const Text(
                          'Drag to move. Tap to edit. Save to update the matching Android widgets.',
                          style: TextStyle(color: Colors.white70, height: 1.4)),
                      for (int index = 0; index < draft.count; index++) ...[
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                              child: Text('Custom ${index + 1}',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: board == index
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                          : Colors.white))),
                          TextButton.icon(
                              icon: const Icon(Icons.add, size: 17),
                              label: const Text('Add item'),
                              onPressed: () => addItem(index)),
                          if (index == draft.count - 1 && index > 0)
                            IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                tooltip: 'Remove widget',
                                onPressed: () => setState(() {
                                      remember();
                                      draft.tiles
                                          .removeWhere((t) => t.board == index);
                                      draft.images.remove('$index');
                                      draft.count--;
                                      selected = null;
                                      board = 0;
                                    })),
                        ]),
                        AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                    color: board == index
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.transparent)),
                            child: LayoutBoard(
                                design: draft,
                                index: index,
                                selected: tile,
                                onBeforeMove: remember,
                                onSelect: (item) => setState(() {
                                      selected = item;
                                      board = index;
                                    }))),
                        if (tile != null && tile.board == index) ...[
                          Row(children: [
                            Text(tile.metric.label),
                            Expanded(
                                child: Slider(
                                    min: .18,
                                    max: tile.metric == Metric.portrait
                                        ? .55
                                        : .95,
                                    value: tile.width,
                                    onChangeStart: (_) => remember(),
                                    onChanged: (v) => setState(() {
                                          tile.width = v;
                                          tile.place(tile.x, tile.y);
                                        }))),
                            IconButton(
                                tooltip: 'Remove',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => setState(() {
                                      remember();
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
                                onChanged: (id) => setState(() {
                                      remember();
                                      tile.source = id == '' ? null : id;
                                    })),
                        ],
                      ],
                      if (draft.count < 4)
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: OutlinedButton.icon(
                                onPressed: () => setState(() {
                                      remember();
                                      selected = null;
                                      board = draft.count++;
                                    }),
                                icon: const Icon(Icons.add),
                                label: const Text('Add widget'))),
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
                              onSelected: (_) => setState(() {
                                    remember();
                                    draft.accent = value;
                                  }))
                      ]),
                      Text('Background   /   Custom ${board + 1}'),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        for (final item in const [
                          ('ring.png', 'Spielberg'),
                          ('monaco.webp', 'Monaco'),
                          ('teams/ferrari_car.webp', 'Ferrari'),
                          ('teams/mercedes_car.webp', 'Mercedes'),
                          ('teams/mclaren_car.webp', 'McLaren'),
                          ('teams/redbullracing_car.webp', 'Red Bull')
                        ])
                          ChoiceChip(
                              label: Text(item.$2),
                              avatar: CircleAvatar(
                                  backgroundImage:
                                      AssetImage('assets/images/${item.$1}')),
                              selected: draft.images['$board'] == item.$1,
                              onSelected: (_) => setState(() {
                                    remember();
                                    draft.images['$board'] = item.$1;
                                  })),
                        OutlinedButton.icon(
                            onPressed: () => setState(() {
                                  remember();
                                  draft.images['$board'] = 'clear';
                                }),
                            icon: Icon(draft.images['$board'] == 'clear'
                                ? Icons.check
                                : Icons.layers_clear),
                            label: const Text('Transparent')),
                        OutlinedButton.icon(
                            onPressed: choosePhoto,
                            icon:
                                const Icon(Icons.add_photo_alternate_outlined),
                            label: const Text('My photo')),
                        if (draft.images.containsKey('$board'))
                          TextButton(
                              onPressed: () => setState(() {
                                    remember();
                                    draft.images.remove('$board');
                                  }),
                              child: const Text('Remove image'))
                      ]),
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
                              selected: !draft.images.containsKey('$board') &&
                                  draft.background == color,
                              onSelected: (_) => setState(() {
                                    remember();
                                    draft.images.remove('$board');
                                    draft.background = color;
                                  }))
                      ]),
                      Row(children: [
                        const Text('Opacity'),
                        Expanded(
                            child: Slider(
                                value: draft.opacity,
                                onChangeStart: (_) => remember(),
                                onChanged: (v) =>
                                    setState(() => draft.opacity = v)))
                      ]),
                      SwitchListTile(
                          title: const Text('Edge glow'),
                          value: draft.glow,
                          onChanged: (v) => setState(() {
                                remember();
                                draft.glow = v;
                              })),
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
      this.onBeforeMove,
      this.onSelect});
  final WidgetDesign design;
  final int index;
  final TileData? selected;
  final VoidCallback? onBeforeMove;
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

          final clear = design.images['$index'] == 'clear';
          final panel = Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: clear
                      ? null
                      : Border.all(color: accent.withValues(alpha: .68)),
                  image: !clear && design.images.containsKey('$index')
                      ? DecorationImage(
                          image: design.backdrop(index)!,
                          alignment: Alignment.bottomCenter,
                          fit: design.images['$index']!.startsWith('teams/')
                              ? BoxFit.contain
                              : BoxFit.cover,
                          opacity: design.opacity,
                          colorFilter: const ColorFilter.mode(
                              Colors.black38, BlendMode.darken))
                      : null,
                  color: clear
                      ? Colors.transparent
                      : Color(design.background)
                          .withValues(alpha: design.opacity),
                  gradient: !clear && design.glow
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
                  boxShadow: !clear && design.glow
                      ? [
                          BoxShadow(
                              color: accent.withValues(alpha: .23),
                              blurRadius: 12)
                        ]
                      : null),
              child: Stack(fit: StackFit.expand, children: [
                if (onSelect != null &&
                    !design.tiles.any((t) => t.board == index))
                  const Center(
                      child: Text('Drop an item here',
                          style: TextStyle(color: Colors.white54))),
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
                onBeforeMove?.call();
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
    final label = driver?.driverName ??
        rosterDriver(id ?? '')?.fullName ??
        'Select driver';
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
        return id == null
            ? const Icon(Icons.person_outline)
            : FittedBox(
                fit: BoxFit.contain,
                child: ImageResolver.heroPortrait(id, label));
      case Metric.number:
        return stat(label, driver?.driverNumber ?? '–');
      case Metric.position:
        if (standings.resultF2(id) case final f?)
          return stat('F2 / $label', ordinalPosition(f.$1));
        return stat(
            label, driver == null ? '–' : ordinalPosition(driver.position));
      case Metric.points:
        if (standings.resultF2(id) case final f?)
          return stat('F2 / $label', '${f.$2} pts');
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
        final headline = context.select<NewsProvider, String?>(
            (p) => p.articles.firstOrNull?.title);
        return Center(
            child: Text(headline ?? 'News unavailable',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)));
      case Metric.race:
        final calendar = context.watch<RacesProvider>();
        final race = calendar.upcomingRaces.firstOrNull;
        return race == null
            ? stat(
                'Next race',
                calendar.isLoading
                    ? 'Loading…'
                    : calendar.races.isEmpty
                        ? 'Unavailable'
                        : 'Season complete')
            : stat(
                race.raceName,
                race.raceDateTime == null
                    ? race.date
                    : DateFormat('dd MMM')
                        .format(race.raceDateTime!.toLocal()));
    }
  }
}

class CustomDashboard extends StatelessWidget {
  const CustomDashboard({super.key, required this.design});
  final WidgetDesign design;
  @override
  Widget build(BuildContext context) => Column(children: [
        for (int i = 0; i < design.count; i++)
          if (design.tiles.any((t) => t.board == i))
            Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(children: [
                  LayoutBoard(design: design, index: i),
                  PinButton(widgetId: 'custom$i')
                ]))
      ]);
}
