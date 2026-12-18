import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/models/standing.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/screens/settings_screen.dart';
import 'package:gridline/widgets/launcher_cards.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Table extends StandingsProvider {
  @override
  List<DriverStanding> get driverStandings => [
        for (final (rank, id, name) in [
          (1, 'russell', 'George Russell'),
          (2, 'albon', 'Alexander Albon'),
          (3, 'norris', 'Lando Norris'),
          (4, 'leclerc', 'Charles Leclerc'),
          (5, 'gasly', 'Pierre Gasly'),
          (6, 'hadjar', 'Isack Hadjar')
        ])
          DriverStanding(
              position: rank,
              driverId: id,
              driverName: name,
              constructorName: 'Ferrari',
              points: 100 - rank.toDouble(),
              wins: 0)
      ];
}

void main() {
  testWidgets(
      'Compact picker sorts by surname, changes roles and saves a test driver',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(360, 580));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final favorites = FavoritesProvider();
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: favorites),
          ChangeNotifierProvider(create: (_) => DriversProvider()),
          ChangeNotifierProvider<StandingsProvider>(create: (_) => _Table()),
        ],
        child: MaterialApp(
            home: Scaffold(
                body: Builder(
                    builder: (context) => TextButton(
                        onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => const DriverPicker()),
                        child: const Text('Open')))))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Alexander Albon')).dy,
        lessThan(tester.getTopLeft(find.text('Pierre Gasly')).dy));
    await tester.tap(find.text('RESERVE'));
    await tester.pumpAndSettle();
    expect(find.text('Paul Aron'), findsOneWidget);
    await tester.tap(find.text('TEST'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dino Beganovic'));
    await tester.pumpAndSettle();
    expect(favorites.favoriteDriverId, 'beganovic');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('F2'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Alexander Dunne'), 160,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alexander Dunne'));
    await tester.pumpAndSettle();
    expect(favorites.favoriteDriverId, 'f2_aledun01');
    expect(DriversProvider().getDriverById('f2_aledun01')?.constructorName,
        'Rodin Motorsport');
    expect(DriversProvider().getDriverById('beganovic')?.constructorName,
        'Ferrari');
  });

  testWidgets(
      'Standings show five leaders and the favorite with correct points',
      (tester) async {
    SharedPreferences.setMockInitialValues({'favoriteDriverId': 'hadjar'});
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider<StandingsProvider>(create: (_) => _Table()),
        ],
        child: const MaterialApp(
            home: Scaffold(
                body: SizedBox(width: 400, child: LauncherStandings())))));
    await tester.pumpAndSettle();
    expect(find.text('94'), findsOneWidget);
    expect(find.text('Isack Hadjar'), findsOneWidget);
    expect(find.text('George Russell'), findsOneWidget);
  });
}
