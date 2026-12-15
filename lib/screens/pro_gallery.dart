import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/pro_provider.dart';
import 'paywall_screen.dart';

const proHighlights = [
  (
    'duel',
    'Head to head',
    'Pick two drivers and compare points, podiums and who finished ahead over their shared races.'
  ),
  (
    'studio',
    'Widget Studio',
    'Drag portraits and stats into place. Save up to four home screen widgets per layout.'
  ),
  (
    'weekend',
    'Race weekend',
    'Check local session times, set reminders and explore results as they arrive.'
  ),
  (
    'news',
    'News filters',
    'Find stories by driver, team or publisher. Search headlines and summaries.'
  )
];

class ProGallery extends StatelessWidget {
  const ProGallery({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pro = context.watch<ProProvider>().isPro;
    return Scaffold(
        appBar: AppBar(title: const FittedBox(child: Text('GRIDLINE PRO'))),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: ListView(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
                        children: [
                          Text('Explore Pro',
                              style: theme.textTheme.headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 6),
                          const Text(
                              'Tap a screenshot to zoom. Previews show example data.'),
                          const SizedBox(height: 12),
                          for (final (i, feature) in proHighlights.indexed)
                            Card(
                                clipBehavior: Clip.antiAlias,
                                margin: const EdgeInsets.only(bottom: 14),
                                child: InkWell(
                                    onTap: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => _Preview(i))),
                                    child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Row(children: [
                                          Expanded(
                                              flex: 5,
                                              child: Hero(
                                                  tag: 'preview-${feature.$1}',
                                                  child: ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                      child: Image.asset(
                                                          'assets/pro/${feature.$1}.webp',
                                                          semanticLabel:
                                                              '${feature.$2} screenshot',
                                                          fit: BoxFit
                                                              .contain)))),
                                          const SizedBox(width: 16),
                                          Expanded(
                                              flex: 6,
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text('0${i + 1}',
                                                        style: TextStyle(
                                                            color: theme
                                                                .colorScheme
                                                                .primary,
                                                            fontWeight:
                                                                FontWeight.w900,
                                                            letterSpacing: 2)),
                                                    const SizedBox(height: 8),
                                                    Text(feature.$2,
                                                        style: theme.textTheme
                                                            .titleLarge
                                                            ?.copyWith(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800)),
                                                    const SizedBox(height: 8),
                                                    Text(feature.$3,
                                                        style: const TextStyle(
                                                            color:
                                                                Colors.white70,
                                                            height: 1.4)),
                                                    const SizedBox(height: 14),
                                                    const Icon(
                                                        Icons.zoom_in_rounded)
                                                  ]))
                                        ])))),
                          Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('And more',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                                fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 8),
                                    const Text(
                                        'Explore Driver DNA and rivalry stats in Pit Wall, compare historical seasons and dig into advanced statistics.',
                                        style: TextStyle(height: 1.45))
                                  ])),
                        ])))),
        bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: FilledButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PaywallScreen())),
                    icon: const Icon(Icons.workspace_premium),
                    label: Text(pro ? 'Manage Pro' : 'View Pro plans')))));
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.index);
  final int index;
  @override
  Widget build(BuildContext context) {
    final item = proHighlights[index];
    return Scaffold(
        backgroundColor: const Color(0xff0d0e0f),
        appBar: AppBar(title: Text(item.$2)),
        body: SafeArea(
            child: InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                    child: Hero(
                        tag: 'preview-${item.$1}',
                        child: Image.asset('assets/pro/${item.$1}.webp',
                            semanticLabel: '${item.$2} preview',
                            fit: BoxFit.contain))))));
  }
}
