import 'package:dio/dio.dart';
import 'package:xml/xml.dart';
import '../models/news_article.dart';

class NewsService {
  final Dio _dio = Dio(
    BaseOptions(
      headers: {
        'User-Agent': 'GRIDLINE/1.0 (F1 Companion App)',
      },
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  // RSS feed sources
  static const List<NewsSource> sources = [
    NewsSource(
      name: 'Formula1.com',
      url: 'https://www.formula1.com/en/latest/all.rss',
      category: 'Official',
    ),
    NewsSource(
      name: 'Motorsport.com',
      url: 'https://www.motorsport.com/rss/f1/news/',
      category: 'Racing',
    ),
    NewsSource(
      name: 'Google News F1',
      url: 'https://news.google.com/rss/search?q=Formula+1&hl=en-US&gl=US&ceid=US:en',
      category: 'Aggregated',
    ),
  ];

  Future<List<NewsArticle>> fetchNews() async {
    final allArticles = <NewsArticle>[];

    // Fetch from all sources in parallel
    final futures = sources.map((source) => _fetchRssFeed(source)).toList();
    final results = await Future.wait(futures, eagerError: false);

    for (final articles in results) {
      allArticles.addAll(articles);
    }

    // Sort by published date (newest first)
    allArticles.sort((a, b) {
      final aDate = a.publishedAt ?? DateTime(2000);
      final bDate = b.publishedAt ?? DateTime(2000);
      return bDate.compareTo(aDate);
    });

    // Remove duplicates by URL
    final seenUrls = <String>{};
    return allArticles.where((article) {
      if (seenUrls.contains(article.url)) return false;
      seenUrls.add(article.url);
      return true;
    }).toList();
  }

  Future<List<NewsArticle>> _fetchRssFeed(NewsSource source) async {
    try {
      final response = await _dio.get(source.url);
      if (response.statusCode != 200) return [];

      final document = XmlDocument.parse(response.data as String);
      final items = document.findAllElements('item');

      return items.take(20).map((item) {
        final fields = <String, String>{};
        for (final child in item.children) {
          if (child is XmlElement) {
            fields[child.name.local] = child.innerText;
          }
        }
        return NewsArticle.fromXml(fields, source.name);
      }).toList();
    } catch (e) {
      // Silently fail for individual sources
      return [];
    }
  }

  // Team news pages (for direct linking)
  static const List<TeamNewsSource> teamNewsSources = [
    TeamNewsSource(name: 'Red Bull Racing', url: 'https://www.redbullracing.com/int-en/news'),
    TeamNewsSource(name: 'Mercedes-AMG Petronas', url: 'https://www.mercedesamgf1.com/en/news/'),
    TeamNewsSource(name: 'Scuderia Ferrari', url: 'https://www.ferrari.com/en-EN/formula1/news'),
    TeamNewsSource(name: 'McLaren F1', url: 'https://www.mclaren.com/racing/formula-1/latest-news/'),
    TeamNewsSource(name: 'Aston Martin F1', url: 'https://www.astonmartinf1.com/en-GB/news'),
    TeamNewsSource(name: 'Alpine F1', url: 'https://www.alpinecars.com/en/formula-1/news/'),
    TeamNewsSource(name: 'Williams Racing', url: 'https://www.williamsf1.com/news'),
    TeamNewsSource(name: 'Haas F1', url: 'https://www.haasf1team.com/news'),
    TeamNewsSource(name: 'Kick Sauber', url: 'https://www.sauber-group.com/news'),
    TeamNewsSource(name: 'Visa Cash App RB', url: 'https://www.visacashapprb.com/news'),
  ];

  // Instagram official accounts
  static const List<SocialSource> instagramSources = [
    SocialSource(name: 'Formula 1', handle: '@f1', url: 'https://www.instagram.com/f1/'),
    SocialSource(name: 'FIA', handle: '@fia', url: 'https://www.instagram.com/fia/'),
  ];
}

class NewsSource {
  final String name;
  final String url;
  final String category;

  const NewsSource({
    required this.name,
    required this.url,
    required this.category,
  });
}

class TeamNewsSource {
  final String name;
  final String url;

  const TeamNewsSource({required this.name, required this.url});
}

class SocialSource {
  final String name;
  final String handle;
  final String url;

  const SocialSource({required this.name, required this.handle, required this.url});
}
