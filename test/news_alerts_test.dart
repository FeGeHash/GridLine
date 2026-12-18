import 'package:flutter_test/flutter_test.dart';
import '../lib/core/services/alerts.dart';
import '../lib/core/models/news_article.dart';

void main() {
  test('F2 roster identifiers match surnames and breaking headlines', () {
    final a = NewsArticle(
        title: 'Dunne signs new deal',
        description: '',
        url: 'https://example.org/a',
        source: 'test',
        publishedAt: DateTime.now());
    expect(mentions(a, 'f2_aledun01'), true);
    expect(mentions(a, 'norris'), false);
    expect(breakingStory(a), true);
    expect(newStories([a], 'f2_aledun01', 0, {a.url}), isEmpty);
  });
}
