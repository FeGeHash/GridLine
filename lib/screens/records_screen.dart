import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models/driver_record.dart';
import '../core/providers/favorites_provider.dart';
import '../core/providers/drivers_provider.dart';
import '../core/providers/standings_provider.dart';
import 'article_viewer_screen.dart';
import 'settings_screen.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key, this.inTour = false});
  final bool inTour;
  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final catalog = DriverRecord.load();
  final search = TextEditingController();
  final scroll = ScrollController();
  String category = 'All categories', query = '';
  bool? favoriteOnly;
  bool history = false;
  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(VoidCallback update) {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(update);
  }

  void reset() {
    search.clear();
    query = '';
    category = 'All categories';
  }

  void openSource(String url) => Navigator.push(context,
      MaterialPageRoute(builder: (_) => ArticleViewerScreen(url: url)));
  Future<void> pick() async {
    await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: const Color(0xff101116),
        builder: (_) => const DriverPicker());
    if (mounted)
      change(() {
        reset();
        history = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final id = context.watch<FavoritesProvider>().favoriteDriverId;
    final mine = favoriteOnly ?? (id != null);
    return Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: !widget.inTour,
            title: const Text('Driver records'),
            actions: [
              IconButton(
                  tooltip: 'Sources and coverage',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showDialog<void>(
                      context: context,
                      builder: (c) => AlertDialog(
                              title: const Text('About these records'),
                              content: const SingleChildScrollView(
                                  child: Text(
                                      'This offline snapshot covers the F1 World Championship through Abu Dhabi 2026. Records include shared marks and group results. For group results, the names identify participants.\n\nHistory lists selected record-breaking moments, including marks since surpassed. A driver may have other achievements outside this collection. Scoring rules differ by era.\n\nRecord data compiled from Wikipedia’s List of Formula One driver records and Formula1.com. Open an entry to check its online source.')),
                              actions: [
                                TextButton(
                                    onPressed: () {
                                      Navigator.pop(c);
                                      openSource(recordIndex);
                                    },
                                    child: const Text('Records index')),
                                TextButton(
                                    onPressed: () => Navigator.pop(c),
                                    child: const Text('Close'))
                              ])))
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: FutureBuilder<List<DriverRecord>>(
                        future: catalog,
                        builder: (context, snapshot) {
                          if (snapshot.hasError)
                            return const Center(
                                child: Text(
                                    'Could not read the records catalog.'));
                          if (!snapshot.hasData)
                            return const Center(
                                child: CircularProgressIndicator());
                          return body(snapshot.data!, mine, id);
                        })))));
  }

  Widget body(List<DriverRecord> all, bool mine, String? id) {
    final personal = id == null
        ? <DriverRecord>[]
        : all.where((r) => r.includes(id)).toList();
    final name = id == null
        ? null
        : personal
                .expand((r) => r.drivers)
                .where((n) => DriverRecord.driverId(n) == id)
                .firstOrNull ??
            context
                .watch<StandingsProvider>()
                .driverStandings
                .where((d) => d.driverId == id)
                .firstOrNull
                ?.driverName ??
            context.watch<DriversProvider>().getDriverById(id)?.fullName ??
            id.replaceAll('_', ' ');
    final scope = mine ? personal : all;
    final records = scope.where((r) => (r.year != null) == history).toList();
    final categories = records.map((r) => r.category).toSet().toList()..sort();
    final results = records
        .where((r) =>
            (category == 'All categories' || r.category == category) &&
            r.search.contains(query))
        .toList();
    if (history) results.sort((a, b) => b.year!.compareTo(a.year!));
    final theme = Theme.of(context);
    return CustomScrollView(
        controller: scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              sliver: SliverToBoxAdapter(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                              value: false, label: Text('All drivers')),
                          ButtonSegment(value: true, label: Text('My favorite'))
                        ],
                        selected: {mine},
                        onSelectionChanged: (v) => change(() {
                              favoriteOnly = v.first;
                              reset();
                              history = mine
                                  ? false
                                  : personal.isNotEmpty &&
                                      personal.every((r) => r.year != null);
                            })),
                    if (mine)
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.star,
                              color: theme.colorScheme.primary),
                          title: Text(name ?? 'Choose a favorite'),
                          trailing: const Icon(Icons.edit_outlined),
                          onTap: pick),
                    const SizedBox(height: 10),
                    if (!mine || id != null) ...[
                      Wrap(children: [
                        for (final past in [false, true])
                          Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                  showCheckmark: false,
                                  selected: history == past,
                                  label: Text(past ? 'History' : 'Records'),
                                  onSelected: (_) => change(() {
                                        history = past;
                                        reset();
                                      })))
                      ]),
                      const SizedBox(height: 10),
                      TextField(
                          controller: search,
                          onChanged: (v) =>
                              change(() => query = recordSearchKey(v.trim())),
                          decoration: InputDecoration(
                              isDense: true,
                              border: const OutlineInputBorder(),
                              hintText: 'Search drivers or records',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close),
                                      onPressed: () => change(() {
                                            query = '';
                                            search.clear();
                                          })))),
                      DropdownButton<String>(
                          isExpanded: true,
                          value: categories.contains(category)
                              ? category
                              : 'All categories',
                          items: [
                            for (final c in ['All categories', ...categories])
                              DropdownMenuItem(value: c, child: Text(c))
                          ],
                          onChanged: (v) => change(() => category = v!)),
                      Text(
                          '${results.length} ${history ? "milestones" : "records"}  •  Through Abu Dhabi 2026',
                          style: theme.textTheme.bodySmall),
                      if (results.isEmpty)
                        Padding(
                            padding: const EdgeInsets.symmetric(vertical: 28),
                            child: Text(scope.isEmpty
                                ? 'No sourced entries for this driver in this edition.'
                                : records.isEmpty
                                    ? (history
                                        ? 'No dated milestones listed. Check Records.'
                                        : 'No current records listed. Check History.')
                                    : 'No matches. Try another driver or category.')),
                      if (results.isEmpty && mine)
                        TextButton(
                            onPressed: () => change(() {
                                  favoriteOnly = false;
                                  history = false;
                                  reset();
                                }),
                            child: const Text('Browse all drivers'))
                    ] else
                      FilledButton.icon(
                          onPressed: pick,
                          icon: const Icon(Icons.person_add_alt),
                          label: const Text('Select driver'))
                  ]))),
          SliverList.builder(
              itemCount: results.length,
              itemBuilder: (context, index) {
                final r = results[index];
                final kind = r.group
                    ? 'Group'
                    : r.drivers.length > 1
                        ? 'Shared'
                        : null;
                return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  [
                                    if (r.year != null) r.year.toString(),
                                    r.category,
                                    if (kind != null) kind
                                  ].join('   /   ').toUpperCase(),
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(letterSpacing: 1.2)),
                              const SizedBox(height: 5),
                              Text(r.title,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                              Text(r.value,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w900)),
                              Text(r.drivers.join('  ·  '),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              if (r.detail.isNotEmpty)
                                Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(r.detail,
                                        style: theme.textTheme.bodySmall)),
                              TextButton.icon(
                                  icon: const Icon(Icons.open_in_new, size: 15),
                                  onPressed: () => openSource(r.source),
                                  label: Text(r.year == null
                                      ? 'Wikipedia source'
                                      : 'Formula1.com source'))
                            ])));
              }),
          const SliverToBoxAdapter(child: SizedBox(height: 26))
        ]);
  }
}
