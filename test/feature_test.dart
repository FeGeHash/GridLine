import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/models/race.dart';
import 'package:gridline/core/models/news_article.dart';
import 'package:gridline/core/services/alerts.dart';
import 'package:gridline/screens/news_screen.dart';
import 'package:gridline/screens/race_weekend_screen.dart';

void main() {
  final a = NewsArticle(
      title: 'Leclerc takes Ferrari pole',
      description: 'Verstappen and Hülkenberg chase',
      url: 'story1',
      source: 'BBC Sport',
      publishedAt: DateTime.fromMillisecondsSinceEpoch(100));
  test('alerts match whole surnames and skip old or seen links', () {
    expect(mentions(a, 'max_verstappen'), isTrue);
    expect(mentions(a, 'hulkenberg'), isTrue);
    expect(mentions(a, 'clerc'), isFalse);
    expect(newStories([a], 'leclerc', 99, {}), [a]);
    expect(newStories([a], 'leclerc', 100, {}), isEmpty);
    expect(newStories([a], 'leclerc', 99, {a.url}), isEmpty);
  });
  test('News Pro intersects publisher, driver, team and keyword', () {
    expect(
        matchesFilters(a,
            source: 'BBC Sport',
            driver: 'leclerc',
            team: 'Ferrari',
            search: 'POLE'),
        isTrue);
    expect(matchesFilters(a, source: 'Sky Sports', driver: 'leclerc'), isFalse);
    expect(matchesFilters(a, team: 'McLaren'), isFalse);
  });
  test('sprint sessions sort by actual start and accept UTC timestamps', () {
    final race = Race.fromJson({
      'date': '2026-03-22',
      'time': '12:00:00Z',
      'Sprint': {'date': '2026-03-21', 'time': '08:00:00Z'},
      'Qualifying': {'date': '2026-03-21', 'time': '13:00:00'},
      'SprintQualifying': {'date': '2026-03-20', 'time': '08:00:00Z'}
    });
    final slots = weekendSlots(race);
    expect(slots.map((s) => s.name),
        ['Sprint qualifying', 'Sprint', 'Qualifying', 'Race']);
    expect(slots.last.start.toUtc(), DateTime.utc(2026, 3, 22, 12));
  });
}
