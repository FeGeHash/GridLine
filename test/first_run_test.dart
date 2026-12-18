import 'package:gridline/core/theme/theme_data.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridline/core/models/standing.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/core/providers/theme_provider.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/providers/news_provider.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/screens/free_tour.dart';
import 'package:gridline/screens/pro_gallery.dart';
import 'package:gridline/screens/paywall_screen.dart';
import 'package:gridline/screens/settings_screen.dart';
import 'package:gridline/screens/widget_studio.dart';
import 'package:gridline/main.dart';

class _Grid extends StandingsProvider {
  @override
  Future<void> loadStandings({String season = 'current'}) async {}
  @override
  final driverStandings = [
    DriverStanding(
        position: 1,
        driverId: 'alonso',
        driverName: 'Fernando Alonso',
        constructorName: 'Aston Martin',
        points: 10,
        wins: 0)
  ];
  @override
  List<DriverStanding> get driverStandingsTop5 => driverStandings;
}

class _Drivers extends DriversProvider {
  @override
  Future<void> loadDrivers({String season = 'current'}) async {}
}

class _News extends NewsProvider {
  @override
  Duration get untilRefresh => const Duration(hours: 1);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Widget app(Widget home, {bool reduce = false}) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LayoutStore()),
            ChangeNotifierProvider(create: (_) => ThemeProvider()),
            ChangeNotifierProvider(create: (_) => ProProvider()),
            ChangeNotifierProvider(create: (_) => FavoritesProvider()),
            ChangeNotifierProvider<DriversProvider>(create: (_) => _Drivers()),
            ChangeNotifierProvider<StandingsProvider>(create: (_) => _Grid()),
            ChangeNotifierProvider(create: (_) => RacesProvider()),
            ChangeNotifierProvider<NewsProvider>(create: (_) => _News()),
          ],
          child: MaterialApp(
              theme: ThemeData.dark(),
              builder: (c, child) => MediaQuery(
                  data: MediaQuery.of(c).copyWith(disableAnimations: reduce),
                  child: child!),
              home: home));
  if (ProProvider.privateBuild) {
    testWidgets('Private Pro can be enabled and locked across launches',
        (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await t.pumpWidget(app(const SettingsScreen(), reduce: true));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Private Pro'), 350,
          scrollable: find.byType(Scrollable).first);
      final pro = t.element(find.byType(SettingsScreen)).read<ProProvider>();
      expect(pro.isPro, isFalse);
      await t.tap(find.text('Unlock'));
      await t.pumpAndSettle();
      expect(pro.isDevUnlock, isTrue);
      final reopened = ProProvider();
      await reopened.initialize();
      expect(reopened.isPro, isTrue);
      reopened.dispose();
      await t.tap(find.text('Lock'));
      await t.pumpAndSettle();
      expect(pro.isPro, isFalse);
      final locked = ProProvider();
      await locked.initialize();
      expect(locked.isPro, isFalse);
      locked.dispose();
    });
  }
  test('Carbon Red is the default and saved palettes are respected', () async {
    final theme = ThemeProvider();
    await Future<void>.delayed(Duration.zero);
    expect(theme.currentTheme, GridLineTheme.carbonRed);
    expect(theme.followTeam, isFalse);
    expect(theme.accentFor('mercedes'), isNull);
    await theme.setTheme(GridLineTheme.apex);
    final restored = ThemeProvider();
    await Future<void>.delayed(Duration.zero);
    expect(restored.currentTheme, GridLineTheme.apex);
  });
  test('Fixed colors survive restart and switching back to team mode',
      () async {
    SharedPreferences.setMockInitialValues({'followTeam': true});
    final initial = ThemeProvider();
    await Future<void>.delayed(Duration.zero);
    final mercedes = initial.accentFor('mercedes');
    final ferrari = initial.accentFor('ferrari');
    expect(mercedes, isNot(ferrari));
    await initial.setTeamColor('mercedes');
    final restored = ThemeProvider();
    await Future<void>.delayed(Duration.zero);
    expect(restored.accentFor('ferrari'), mercedes);
    await restored.setFollowTeam(true);
    expect(restored.accentFor('ferrari'), ferrari);
    await restored.setFollowTeam(false);
    expect(restored.accentFor('ferrari'), mercedes);
  });
  testWidgets(
      'Fresh launch, driver selection, free screens and one-time completion',
      (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await t.binding.setSurfaceSize(const Size(320, 540));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const MainNavigation(autoTour: true)));
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      await t.tap(find.text(label));
      await t.pump();
      if (label == "Next")
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
      await t.pumpAndSettle();
    }

    await tap('Choose my driver');
    await tap('Fernando Alonso');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('favoriteDriverId'), 'alonso');
    expect(find.text('FREE TOUR   /   2 OF 10'), findsOneWidget);
    await t.tap(find.byTooltip('Previous step'));
    await t.pumpAndSettle();
    expect(find.byType(DriverPicker), findsOneWidget);
    await tap('Fernando Alonso');
    await tap('Ferrari');
    expect(prefs.getString('favoriteConstructorId'), 'ferrari');
    await tap('Color');
    await t.ensureVisible(find.text('Mercedes turquoise'));
    await t.pumpAndSettle();
    await tap('Mercedes turquoise');
    expect(prefs.getString('fixedTeam'), 'mercedes');
    await tap('Next');
    for (final title in [
      'Driver records',
      'Race calendar',
      'Pit Wall',
      'WIDGETS',
      'NEWS',
      'Driver alerts'
    ]) {
      await tap('Next');
      expect(find.text(title), findsOneWidget);
      expect(find.text('Driver DNA'), findsNothing);
      expect(find.textContaining('Widget Studio'), findsNothing);
      expect(find.byType(PaywallScreen), findsNothing);
    }
    await tap('Finish tour');
    expect(find.byType(ProGallery), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(prefs.getBool(FreeTour.seenKey), true);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(app(const MainNavigation(autoTour: true)));
    await t.pumpAndSettle();
    expect(find.byType(FreeTour), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Skip remembers choice, replay works and gallery is free',
      (t) async {
    await t.binding.setSurfaceSize(const Size(360, 680));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const SettingsScreen(), reduce: true));
    await t.pumpAndSettle();
    Future<void> scrollTap(String label) async {
      await t.scrollUntilVisible(find.text(label), 220,
          scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await t.tap(find.text(label));
      await t.pump();
      if (label == "Next")
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
      await t.pumpAndSettle();
    }

    await scrollTap('Show Pro Features');
    expect(find.byType(ProGallery), findsOneWidget);
    await t.tap(find.text('Head to head'));
    await t.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('And more'), 240,
        scrollable: find.byType(Scrollable).first);
    await t.pageBack();
    await t.pumpAndSettle();
    await scrollTap('Replay tutorial');
    await t.tap(find.text('Choose my driver'));
    await t.pumpAndSettle();
    await t.tap(find.text('Skip tour'));
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getBool(FreeTour.seenKey),
        true);
    expect(find.byType(FreeTour), findsNothing);
  });
}
