import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/theme_data.dart';
import 'package:url_launcher/url_launcher.dart';

class NewsItem {
  final String title;
  final String publisher;
  final DateTime date;
  final String? imageUrl;
  final String summary;
  final String url;
  final String category;

  NewsItem({
    required this.title,
    required this.publisher,
    required this.date,
    this.imageUrl,
    required this.summary,
    required this.url,
    required this.category,
  });
}

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final List<NewsItem> _newsItems = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  
  final List<String> _categories = [
    'All', 'Formula 1', 'Teams', 'Drivers', 'Technical', 'Rumors'
  ];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    setState(() => _isLoading = true);
    
    // Simulated news data - in production, this would come from RSS/API
    await Future.delayed(const Duration(milliseconds: 500));
    
    setState(() {
      _newsItems.addAll([
        NewsItem(
          title: 'F1 2026 Regulations Unveiled: New Era Begins',
          publisher: 'Formula 1',
          date: DateTime.now().subtract(const Duration(hours: 2)),
          summary: 'The FIA has officially revealed the 2026 technical regulations, featuring active aero and sustainable fuels.',
          url: 'https://www.formula1.com',
          category: 'Formula 1',
        ),
        NewsItem(
          title: 'McLaren Extends Contract with Lead Driver',
          publisher: 'Motorsport.com',
          date: DateTime.now().subtract(const Duration(hours: 8)),
          summary: 'McLaren has announced a multi-year contract extension, securing their driver lineup through 2027.',
          url: 'https://www.motorsport.com',
          category: 'Teams',
        ),
        NewsItem(
          title: 'Red Bull Unveils Major Upgrade Package',
          publisher: 'The Race',
          date: DateTime.now().subtract(const Duration(days: 1)),
          summary: 'Red Bull brings significant aerodynamic updates to the upcoming race, targeting improved downforce.',
          url: 'https://www.the-race.com',
          category: 'Technical',
        ),
        NewsItem(
          title: 'Ferrari Testing New Floor Design in Wind Tunnel',
          publisher: 'Autosport',
          date: DateTime.now().subtract(const Duration(days: 1)),
          summary: 'Ferrari is reportedly working on a revised floor concept aimed at improving straight-line speed.',
          url: 'https://www.autosport.com',
          category: 'Technical',
        ),
        NewsItem(
          title: 'Driver Market Heats Up: Multiple Seats in Play',
          publisher: 'F1 Insider',
          date: DateTime.now().subtract(const Duration(days: 2)),
          summary: 'With several contracts expiring, the 2026 driver market is shaping up to be one of the most active in recent years.',
          url: 'https://www.f1insider.com',
          category: 'Rumors',
        ),
      ]);
      _isLoading = false;
    });
  }

  List<NewsItem> get _filteredNews {
    if (_selectedCategory == 'All') return _newsItems;
    return _newsItems.where((item) => item.category == _selectedCategory).toList();
  }

  Future<void> _openArticle(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('NEWS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadNews,
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() => _selectedCategory = category);
                  },
                  selectedColor: theme.colorScheme.primary,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          // News list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredNews.isEmpty
                    ? Center(
                        child: Text(
                          'No news in this category',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredNews.length,
                        itemBuilder: (context, index) {
                          final item = _filteredNews[index];
                          return _NewsCard(
                            item: item,
                            onTap: () => _openArticle(item.url),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsItem item;
  final VoidCallback onTap;

  const _NewsCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category and publisher
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.category,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item.publisher,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDate(item.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Title
              Text(
                item.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Summary
              Text(
                item.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // Read more
              Row(
                children: [
                  Text(
                    'Read Article',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new,
                    size: 14,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
