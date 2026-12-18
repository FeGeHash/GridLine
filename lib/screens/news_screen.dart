import 'dart:async';
import '../core/models/standing.dart';
import '../core/providers/standings_provider.dart';
import '../core/api/news_service.dart';
import '../core/models/roster.dart';
import '../core/services/alerts.dart';
import 'paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/providers/news_provider.dart';
import '../core/models/news_article.dart';
import 'article_viewer_screen.dart';
import '../core/theme/dashboard.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key, this.inTour = false});
  final bool inTour;
  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> with WidgetsBindingObserver {
  Timer? _timer;
  bool _visible = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible =
        TickerMode.of(context) && (ModalRoute.isCurrentOf(context) ?? true);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _schedule();
  void _schedule() {
    _timer?.cancel();
    if (!_visible ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed)
      return;
    final news = context.read<NewsProvider>();
    final delay = news.untilRefresh;
    _timer = Timer(delay, () async {
      await news.refreshIfDue();
      if (!mounted ||
          !_visible ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed)
        return;
      if (news.untilRefresh == Duration.zero) {
        _timer = Timer(const Duration(minutes: 1), _schedule);
      } else {
        _schedule();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  String? driver, team, source;
  String search = '';
  int reset = 0;
  Widget select(String hint, String? value, Map<String, String> labels,
          void Function(String?) change) =>
      DropdownButton<String>(
          isExpanded: true,
          value: labels.containsKey(value) ? value : null,
          hint: Text(hint),
          items: [
            DropdownMenuItem(value: null, child: Text(hint)),
            for (final entry
                in (labels.entries.toList()
                  ..sort((a, b) => a.value.compareTo(b.value))))
              DropdownMenuItem(
                  value: entry.key,
                  child: Text(entry.value, overflow: TextOverflow.ellipsis))
          ],
          onChanged: (v) => setState(() => change(v)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Consumer<NewsProvider>(
                    builder: (context, provider, child) {
                      final theme = Theme.of(context);

                      final rows = context
                              .watch<StandingsProvider?>()
                              ?.driverStandings ??
                          const <DriverStanding>[];
                      final people = {
                        for (final entry
                            in {...reserveRoster, ...testRoster}.entries)
                          entry.key: entry.value.$2,
                        for (final d in rows) d.driverId: d.driverName
                      };
                      final teams = {
                        for (final d in rows)
                          d.constructorName: d.constructorName
                      };
                      final articles = provider.filteredArticles
                          .where((a) =>
                              !provider.canFilter ||
                              provider.showBookmarksOnly ||
                              matchesFilters(a,
                                  driver: people.containsKey(driver)
                                      ? driver
                                      : null,
                                  team: teams.containsKey(team) ? team : null,
                                  source: source,
                                  search: search))
                          .toList();
                      return RefreshIndicator(
                          onRefresh: provider.loadNews,
                          child: CustomScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            slivers: [
                              // Header
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 16, 20, 12),
                                  child: Row(
                                    children: [
                                      Container(
                                          color: theme.colorScheme.primary,
                                          width: 4,
                                          height: 18),
                                      const SizedBox(width: 12),
                                      Text(
                                        'NEWS',
                                        style: TextStyle(
                                          fontFamily: 'Montserrat',
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -.45,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      const Spacer(),
                                      // Bookmark toggle
                                      if (provider.bookmarkCount > 0)
                                        GestureDetector(
                                          onTap: provider.toggleBookmarksView,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: provider.showBookmarksOnly
                                                  ? theme.colorScheme.primary
                                                  : theme.colorScheme.primary
                                                      .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.bookmark,
                                                  color:
                                                      provider.showBookmarksOnly
                                                          ? Colors.white
                                                          : theme.colorScheme
                                                              .primary,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${provider.bookmarkCount}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: provider
                                                            .showBookmarksOnly
                                                        ? Colors.white
                                                        : theme.colorScheme
                                                            .primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      const SizedBox(width: 8),
                                      if (!provider.isLoading)
                                        IconButton(
                                          icon: Icon(
                                            Icons.refresh,
                                            size: 20,
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.6),
                                          ),
                                          onPressed: () => provider.loadNews(),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              if (provider.error != null)
                                SliverToBoxAdapter(
                                    child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 20),
                                        child: Text(provider.error!))),
                              // Category filter
                              if (!widget.inTour)
                                SliverToBoxAdapter(
                                  child: SizedBox(
                                    height: 50,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      itemCount: provider.categories.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 8),
                                      itemBuilder: (context, index) {
                                        final category =
                                            provider.categories[index];
                                        final locked =
                                            index > 0 && !provider.canFilter;
                                        final isSelected =
                                            !provider.showBookmarksOnly &&
                                                provider.selectedCategory ==
                                                    category;
                                        return FilterChip(
                                          avatar: locked
                                              ? const Icon(Icons.lock_outline,
                                                  size: 15)
                                              : null,
                                          tooltip: locked
                                              ? 'Filter by $category with Pro'
                                              : category,
                                          label: Text(category),
                                          selected: isSelected,
                                          onSelected: (_) {
                                            if (locked) {
                                              Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: (_) =>
                                                          const PaywallScreen()));
                                              return;
                                            }
                                            provider.selectCategory(category);
                                          },
                                          selectedColor:
                                              theme.colorScheme.primary,
                                          backgroundColor: theme.colorScheme
                                              .surfaceContainerHighest
                                              .withValues(alpha: 0.3),
                                          labelStyle: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : theme.colorScheme.onSurface
                                                    .withValues(alpha: 0.7),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              const SliverToBoxAdapter(
                                  child: SizedBox(height: 8)),
                              if (!widget.inTour &&
                                  provider.canFilter &&
                                  !provider.showBookmarksOnly)
                                SliverToBoxAdapter(
                                    child: ExpansionTile(
                                        leading: const Icon(Icons.tune),
                                        title: Text([
                                          driver,
                                          team,
                                          source,
                                          if (search.isNotEmpty) search
                                        ].nonNulls.isEmpty
                                            ? 'News Pro filters'
                                            : 'News Pro • Filters active'),
                                        childrenPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 18, vertical: 8),
                                        children: [
                                      TextField(
                                          key: ValueKey(reset),
                                          decoration: const InputDecoration(
                                              hintText:
                                                  'Search headlines and summaries',
                                              prefixIcon: Icon(Icons.search)),
                                          onChanged: (v) =>
                                              setState(() => search = v)),
                                      select('All drivers', driver, people,
                                          (v) => driver = v),
                                      select('All teams', team, teams,
                                          (v) => team = v),
                                      select(
                                          'Every publisher',
                                          source,
                                          {
                                            for (final s in NewsService.sources)
                                              s.name: s.name
                                          },
                                          (v) => source = v),
                                      TextButton(
                                          onPressed: () {
                                            provider.selectCategory('All news');
                                            setState(() {
                                              driver = team = source = null;
                                              search = '';
                                              reset++;
                                            });
                                          },
                                          child: const Text('Clear filters'))
                                    ])),
                              // News list
                              if (provider.isLoading &&
                                  provider.articles.isEmpty)
                                const SliverFillRemaining(
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              else if (articles.isEmpty)
                                SliverToBoxAdapter(
                                  child: Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.article_outlined,
                                          size: 64,
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.3),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          provider.showBookmarksOnly
                                              ? 'No saved articles'
                                              : 'No matching stories',
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              else
                                SliverList(
                                  delegate: SliverChildBuilderDelegate(
                                    (context, index) {
                                      final article = articles[index];
                                      return _NewsCard(article: article);
                                    },
                                    childCount: articles.length,
                                  ),
                                ),
                              // Bottom spacing for nav
                              const SliverToBoxAdapter(
                                  child: SizedBox(height: 100)),
                            ],
                          ));
                    },
                  )))),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsArticle article;

  const _NewsCard({required this.article});

  void _openArticle(BuildContext context) {
    Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => ArticleViewerScreen(url: article.url)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RacingFrame(
      child: InkWell(
        onTap: () => _openArticle(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Source and date
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      article.source,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(article.publishedAt),
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const Spacer(),
                  // Bookmark button
                  InkWell(
                    onTap: () {
                      final newsProvider = context.read<NewsProvider>();
                      newsProvider.toggleBookmark(article.url);
                    },
                    child: Icon(
                      context.watch<NewsProvider>().isBookmarked(article.url)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.open_in_new,
                    size: 14,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (article.imageUrl != null)
                ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(article.imageUrl!,
                        cacheWidth:
                            (MediaQuery.sizeOf(context).width.clamp(1, 620) *
                                    MediaQuery.devicePixelRatioOf(context))
                                .round()
                                .clamp(1, 1440),
                        filterQuality: FilterQuality.low,
                        width: double.infinity,
                        height: 155,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink())),
              const SizedBox(height: 8),
              // Title
              Text(
                article.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (article.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  article.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 10),
              // Category tag
              Text(
                article.category,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary.withValues(alpha: 0.8),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(date);
    }
  }
}

bool matchesFilters(NewsArticle a,
    {String? driver, String? team, String? source, String search = ''}) {
  final text = normalize(a.title + ' ' + a.description);
  return (driver == null || mentions(a, driver)) &&
      (team == null || text.contains(normalize(team))) &&
      (source == null || source == a.source) &&
      text.contains(normalize(search.trim()));
}
