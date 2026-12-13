import 'paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/providers/news_provider.dart';
import '../core/models/news_article.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/dashboard.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Consumer<NewsProvider>(
                    builder: (context, provider, child) {
                      final theme = Theme.of(context);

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
                                      Icon(Icons.article,
                                          color: theme.colorScheme.primary,
                                          size: 24),
                                      const SizedBox(width: 12),
                                      Text(
                                        'NEWS',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      const Spacer(),
                                      // Bookmark toggle (PRO feature indicator)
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
                                      final isSelected = !provider
                                              .showBookmarksOnly &&
                                          provider.selectedCategory == category;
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
                                        backgroundColor: theme
                                            .colorScheme.surfaceContainerHighest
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
                              // News list
                              if (provider.isLoading &&
                                  provider.articles.isEmpty)
                                const SliverFillRemaining(
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              else if (provider.filteredArticles.isEmpty)
                                SliverFillRemaining(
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
                                              : 'No news available',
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
                                      final article =
                                          provider.filteredArticles[index];
                                      return _NewsCard(article: article);
                                    },
                                    childCount:
                                        provider.filteredArticles.length,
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

  Future<void> _openArticle(BuildContext context) async {
    try {
      if (await launchUrl(Uri.parse(article.url),
          mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // The device may have no browser available.
    }
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open article')));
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
