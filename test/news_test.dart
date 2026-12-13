import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/api/news_service.dart';
import 'package:gridline/core/models/news_article.dart';
import 'package:gridline/core/providers/news_provider.dart';
import 'package:gridline/screens/news_screen.dart';
import 'package:provider/provider.dart';

class _Feed implements NewsService {
  int calls = 0;
  @override
  Future<List<NewsArticle>> fetchNews() async {
    if (++calls > 1) return [];
    return NewsService.parseFeed("""
      <rss><channel><item><title>Winter testing</title>
      <link>https://www.bbc.co.uk/sport/formula1/example</link>
      <pubDate>Sat, 12 Dec 2026 13:27:56 +0200</pubDate>
      </item></channel></rss>""", 'BBC Sport');
  }
}

void main() {
  test(
      'Free access always returns all news when a topic is requested or Pro ends',
      () async {
    final news = NewsProvider(service: _Feed());
    await news.loadNews();
    expect(news.categories,
        ['All news', 'Driver', 'Team', 'Race', 'Technical', 'Driver Market']);
    news.selectCategory('Team');
    expect(news.filteredArticles, hasLength(1));
    news.updateFilterAccess(true);
    news.selectCategory('Team');
    expect(news.filteredArticles, isEmpty);
    news.updateFilterAccess(false);
    expect(news.selectedCategory, 'All news');
    expect(news.filteredArticles, hasLength(1));
    news.dispose();
  });

  test('An article can match multiple Pro topics', () {
    final article = NewsArticle.fromXml(
        {'title': 'Carlos Sainz signs Williams contract'}, 'BBC Sport');
    expect(
        article.topics, unorderedEquals(['Driver', 'Team', 'Driver Market']));
  });

  testWidgets(
      'Fresh news skips automatic retries and survives an offline refresh',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final feed = _Feed();
    final news = NewsProvider(service: feed);
    await news.loadNews();
    expect(news.articles.single.publishedAt!.toUtc(),
        DateTime.utc(2026, 12, 12, 11, 27, 56));
    await news.refreshIfDue();
    expect(feed.calls, 1);
    await tester.pumpWidget(ChangeNotifierProvider.value(
        value: news,
        child: MaterialApp(theme: ThemeData.dark(), home: const NewsScreen())));
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(feed.calls, 2);
    expect(find.text('Winter testing'), findsOneWidget);
    expect(news.error, isNotNull);
  });
}
