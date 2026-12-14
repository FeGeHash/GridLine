import 'package:gridline/screens/pit_wall.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridline/core/models/race.dart';
import 'package:gridline/core/models/standing.dart';
import 'package:gridline/core/api/jolpica_api.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/screens/calendar_screen.dart';
import 'package:gridline/screens/duel_screen.dart';
import 'package:gridline/screens/paywall_screen.dart';

class _Schedule extends RacesProvider {
  @override
  final races = [
    for (int i = 1; i <= 2; i++)
      Race.fromJson({
        'season': '2026',
        'round': '$i',
        'date': '2026-06-07',
        'time': '13:00:00Z',
        'raceName': 'Race $i',
        if (i == 2) 'Sprint': {'date': '2026-06-06', 'time': '10:00:00Z'}
      })
  ];
}

class _Grid extends StandingsProvider {
  @override
  final driverStandings = [
    for (int i = 1; i <= 3; i++)
      DriverStanding(
          position: i,
          driverId: 'd$i',
          driverName: 'Driver $i',
          constructorName: 'Test',
          points: 0,
          wins: 0)
  ];
}

class _Results extends JolpicaApi {
  int calls = 0;
  @override
  Future<List<Result>> getDriverSeasonResults(
      {required String driverId, String season = 'current'}) async {
    calls++;
    return [
      for (int i = 1; i <= 6; i++)
        {
          'round': '$i',
          'raceName': 'Race $i',
          'position': driverId == 'd1' ? '1' : '4',
          'points': driverId == 'd1' ? '25' : '12'
        }
    ];
  }
}

void main() {
  testWidgets('Pit Wall simulates a round, saves picks and gates DNA',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.binding.setSurfaceSize(const Size(380, 1050));
    addTearDown(() => t.binding.setSurfaceSize(null));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(pitChannel,
        (call) async {
      expect(call.method, 'simulate');
      expect(call.arguments['order'], ['d1', 'd2', 'd3']);
      return {'d1': 25, 'd2': 18, 'd3': 15};
    });
    await t.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider<StandingsProvider>(create: (_) => _Grid()),
      ChangeNotifierProvider<RacesProvider>(create: (_) => _Schedule()),
      ChangeNotifierProvider(create: (_) => ProProvider())
    ], child: const MaterialApp(home: PitWall())));
    Future<void> tap(String label) async {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }

    await tap('Championship');
    await tap('Simulate round');
    expect(find.text('Projected standings'), findsOneWidget);
    await tap('Predictions');
    await tap('Save picks');
    expect(
        (await SharedPreferences.getInstance()).getStringList('picks.2026.1'),
        ['d1', 'd1', 'd2', 'd3']);
    await tap('Load saved picks');
    expect(find.text('Picks restored'), findsOneWidget);
    await tap('Driver DNA');
    await tap('Unlock Driver DNA • PRO');
    expect(find.byType(PaywallScreen), findsOneWidget);
  });
  test('Only shared rounds sorted newest first and retirements do not win', () {
    final a = [
      {'round': '2', 'position': '1'},
      {'round': '10', 'position': 'R'},
      {'round': '5'}
    ];
    final b = [
      {'round': '10', 'position': '4'},
      {'round': '2', 'position': '3'}
    ];
    final pairs = sharedRounds(a, b);
    expect(pairs.length, 2);
    expect(finishOrder(pairs.first), 0);
    expect(finishOrder(pairs.last), -1);
  });
  testWidgets('Free calendar filters sprint races, saves and displays UTC',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(ChangeNotifierProvider<RacesProvider>(
        create: (_) => _Schedule(),
        child: const MaterialApp(home: SeasonCalendar())));
    await t.pumpAndSettle();
    await t.tap(find.text('Sprints'));
    await t.pumpAndSettle();
    expect(find.text('Race 1'), findsNothing);
    await t.tap(find.byTooltip('Save race'));
    await t.pumpAndSettle();
    expect((await SharedPreferences.getInstance()).getStringList('saved_races'),
        ['2026/2']);
    await t.tap(find.text('Saved'));
    await t.pumpAndSettle();
    await t.tap(find.text('Local'));
    await t.pumpAndSettle();
    expect(find.textContaining('13:00'), findsOneWidget);
    await t.tap(find.text('Race 2'));
    await t.pumpAndSettle();
    expect(find.text('Sprint'), findsOneWidget);
  });
  testWidgets('Pro gate blocks requests, recent comparison reuses results',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final api = _Results();
    final pro = ProProvider();
    await t.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: pro),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider<StandingsProvider>(create: (_) => _Grid())
    ], child: MaterialApp(home: DuelScreen(api: api))));
    await t.pump();
    expect(find.byType(PaywallScreen), findsOneWidget);
    expect(api.calls, 0);
    await pro.unlockDevMode();
    await t.pumpAndSettle();
    expect(find.text('150'), findsOneWidget);
    await t.tap(find.text('Last five'));
    await t.pumpAndSettle();
    expect(find.text('125'), findsOneWidget);
    await t.tap(find.text('VS'));
    await t.pumpAndSettle();
    final sides =
        t.widgetList<DuelPortrait>(find.byType(DuelPortrait)).toList();
    expect(sides.map((s) => s.driver.driverId), ['d2', 'd1']);
    expect(sides.map((s) => s.onLeft), [true, false]);
    expect(api.calls, 2);
  });
}
