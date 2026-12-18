import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridline/main.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/news_provider.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/core/providers/theme_provider.dart';
import 'package:gridline/screens/news_screen.dart';
import 'package:gridline/screens/widget_studio.dart';
import 'package:gridline/screens/grid_home.dart';
import 'package:gridline/widgets/launcher_publisher.dart';
import 'package:gridline/widgets/launcher_cards.dart';

class _Drivers extends DriversProvider {
  @override
  Future<void> loadDrivers({String season = 'current'}) async {}
}

class _Standings extends StandingsProvider {
  @override
  Future<void> loadStandings({String season = 'current'}) async {}
}

class _News extends NewsProvider {
  int refreshes = 0;
  @override
  Future<void> refreshIfDue() async {
    refreshes++;
  }
}

void main() {
  late _News news;
  late int newsStarts, calendarStarts;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    news = _News();
    newsStarts = calendarStarts = 0;
  });
  Widget app(Widget home) => MultiProvider(providers: [
        ChangeNotifierProvider(create: (_) => LayoutStore()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ProProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider<DriversProvider>(create: (_) => _Drivers()),
        ChangeNotifierProvider<StandingsProvider>(create: (_) => _Standings()),
        ChangeNotifierProvider<RacesProvider>(create: (_) {
          calendarStarts++;
          return RacesProvider();
        }),
        ChangeNotifierProvider<NewsProvider>(create: (_) {
          newsStarts++;
          return news;
        }),
      ], child: MaterialApp(theme: ThemeData.dark(), home: home));

  testWidgets(
      'Only visited tabs mount, news sleeps offscreen and retains state',
      (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    try {
      await t.binding.setSurfaceSize(const Size(390, 840));
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(app(const MainNavigation()));
      await t.pumpAndSettle();
      expect(t.element(find.byType(GridHome)).read<ThemeProvider>().classic,
          isFalse);
      expect(find.text('FEATURED DRIVER'), findsNothing);
      expect(find.byType(GridHome, skipOffstage: false), findsOneWidget);
      expect(find.byType(NewsScreen, skipOffstage: false), findsNothing);
      expect(newsStarts, 0);
      expect(find.text('Quiz'), findsOneWidget);
      expect(find.text('Predictions'), findsOneWidget);
      expect(find.text('Widgets'), findsOneWidget);
      expect(find.text('News'), findsOneWidget);
      expect(find.text('Teams'), findsOneWidget);
      expect(find.text('Records'), findsOneWidget);
      expect(find.text('Drivers'), findsOneWidget);
      expect(find.text('Pit Wall'), findsOneWidget);
      expect(calendarStarts, 1); // Dashboard and launcher share one schedule.
      await t.tap(find.text('Explore'));
      await t.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.byType(NewsScreen, skipOffstage: false), findsNothing);
      await t.tap(find.text('Racing'));
      await t.pumpAndSettle();
      expect(find.text('Race calendar'), findsOneWidget);
      await t.tap(find.text('Standings'));
      await t.pumpAndSettle();
      await t.tap(find.text('F2'));
      await t.pumpAndSettle();
      expect(find.text('Alexander Dunne'), findsOneWidget);
      await t.tap(find.text('Races'));
      await t.pumpAndSettle();
      expect(find.text('Race calendar'), findsOneWidget);
      await t.tap(find.text('News').last);
      await t.pumpAndSettle();
      expect(newsStarts, 1);
      final state = t.state(find.byType(NewsScreen));
      await t.tap(find.text('Home'));
      await t.pumpAndSettle();
      final count = news.refreshes;
      await t.pump(const Duration(minutes: 16));
      expect(news.refreshes, count);
      expect(find.text('Quiz'), findsOneWidget);
      expect(find.text('Predictions'), findsOneWidget);
      expect(find.text('Widgets'), findsOneWidget);
      expect(find.text('News'), findsOneWidget);
      expect(find.text('Teams'), findsOneWidget);
      expect(find.text('Records'), findsOneWidget);
      expect(find.text('Drivers'), findsOneWidget);
      expect(find.text('Pit Wall'), findsOneWidget);
      expect(calendarStarts, 1); // Dashboard and launcher share one schedule.
      await t.tap(find.text('News').last);
      await t.pumpAndSettle();
      expect(t.state(find.byType(NewsScreen)), same(state));
      expect(news.refreshes, greaterThan(count));
    } finally {
      await t.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = null;
      await t.binding.setSurfaceSize(null);
    }
  });
  testWidgets(
      'Launcher snapshots stay off first frame and do not request unused news',
      (t) async {
    await t.pumpWidget(app(const Scaffold(body: LauncherPublisher())));
    expect(find.byType(MonacoWeekend), findsNothing);
    await t.pump(const Duration(milliseconds: 360));
    expect(find.byType(MonacoWeekend), findsNWidgets(2));
    expect(newsStarts, 0);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
