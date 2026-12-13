import 'package:flutter/foundation.dart' show compute;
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
        name: 'BBC Sport',
        url: 'https://feeds.bbci.co.uk/sport/formula1/rss.xml',
        category: 'Racing'),
    NewsSource(
        name: 'Sky Sports',
        url: 'https://www.skysports.com/rss/12433',
        category: 'Racing'),
    NewsSource(
        name: 'Motorsport.com',
        url: 'https://www.motorsport.com/rss/f1/news/',
        category: 'Racing'),
    NewsSource(
        name: 'Autosport',
        url: 'https://www.autosport.com/rss/f1/news/',
        category: 'Racing'),
    NewsSource(
        name: 'PlanetF1',
        url: 'https://www.planetf1.com/feed',
        category: 'Racing'),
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
      final response = await _dio.get<String>(source.url,
          options: Options(responseType: ResponseType.plain));
      if (response.statusCode != 200) return [];

      final xml = response.data!;
      if (xml.length < 24000) return parseFeed(xml, source.name);
      return await compute(_parseLargeFeed, (xml, source.name));
    } catch (e) {
      // Silently fail for individual sources
      return [];
    }
  }

  static List<NewsArticle> _parseLargeFeed((String, String) input) =>
      parseFeed(input.$1, input.$2);

  static List<NewsArticle> parseFeed(String xml, String source) {
    final articles = <NewsArticle>[];
    for (final item in XmlDocument.parse(xml).findAllElements('item')) {
      final fields = <String, String>{};
      for (final child in item.childElements) {
        final tag = child.name.local;
        fields[tag] = child.innerText.trim();
        if (tag == 'thumbnail' ||
            (tag == 'enclosure' &&
                (child.getAttribute('type') ?? '').startsWith('image/'))) {
          final image = child.getAttribute('url');
          if (image != null && image.startsWith('https://'))
            fields['image'] = image;
        }
      }
      final uri = Uri.tryParse(fields['link'] ?? fields['guid'] ?? '');
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          (fields['title'] ?? '').isEmpty) continue;
      articles.add(NewsArticle.fromXml(fields, source));
      if (articles.length == 20) break;
    }
    return articles;
  }

  // Team news pages (for direct linking)
  static const List<TeamNewsSource> teamNewsSources = [
    TeamNewsSource(
        name: 'Red Bull Racing',
        url: 'https://www.redbullracing.com/int-en/news'),
    TeamNewsSource(
        name: 'Mercedes-AMG Petronas',
        url: 'https://www.mercedesamgf1.com/en/news/'),
    TeamNewsSource(
        name: 'Scuderia Ferrari',
        url: 'https://www.ferrari.com/en-EN/formula1/news'),
    TeamNewsSource(
        name: 'McLaren F1',
        url: 'https://www.mclaren.com/racing/formula-1/latest-news/'),
    TeamNewsSource(
        name: 'Aston Martin F1',
        url: 'https://www.astonmartinf1.com/en-GB/news'),
    TeamNewsSource(
        name: 'Alpine F1',
        url: 'https://www.alpinecars.com/en/formula-1/news/'),
    TeamNewsSource(
        name: 'Williams Racing', url: 'https://www.williamsf1.com/news'),
    TeamNewsSource(name: 'Haas F1', url: 'https://www.haasf1team.com/news'),
    TeamNewsSource(
        name: 'Kick Sauber', url: 'https://www.sauber-group.com/news'),
    TeamNewsSource(
        name: 'Visa Cash App RB', url: 'https://www.visacashapprb.com/news'),
  ];

  // Instagram official accounts
  static const List<SocialSource> instagramSources = [
    SocialSource(
        name: 'Formula 1', handle: '@f1', url: 'https://www.instagram.com/f1/'),
    SocialSource(
        name: 'FIA', handle: '@fia', url: 'https://www.instagram.com/fia/'),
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

  const SocialSource(
      {required this.name, required this.handle, required this.url});
}
