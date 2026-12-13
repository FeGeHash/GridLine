import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/models/driver.dart';
import 'package:gridline/core/models/standing.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/core/theme/dashboard.dart';
import 'package:gridline/widgets/favorite_driver_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Drivers extends DriversProvider {
  @override
  Driver getDriverById(String id) => id == 'leclerc'
      ? Driver(driverId: id, givenName: 'Charles', familyName: 'Leclerc')
      : Driver(driverId: id, givenName: 'Lando', familyName: 'Norris');
}

class _Standings extends StandingsProvider {
  @override
  List<DriverStanding> get driverStandings => [
        for (final entry in {'leclerc': 'Ferrari', 'norris': 'McLaren'}.entries)
          DriverStanding(
              position: 3,
              driverId: entry.key,
              driverName: entry.key,
              constructorName: entry.value,
              points: 173,
              wins: 1),
      ];
}

void main() {
  testWidgets(
      'Switching favorites updates the portrait card and team at phone width',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({'favoriteDriverId': 'leclerc'});
    final favorites = FavoritesProvider();
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: favorites),
      ChangeNotifierProvider<DriversProvider>(create: (_) => _Drivers()),
      ChangeNotifierProvider<StandingsProvider>(create: (_) => _Standings()),
    ], child: const MaterialApp(home: Scaffold(body: FavoriteDriverCard()))));
    await tester.pumpAndSettle();
    expect(find.text('Charles Leclerc'), findsOneWidget);
    expect(find.text('Ferrari'), findsOneWidget);
    expect(constructorAccent('ferrari'), const Color(0xffef192a));
    await favorites.setFavoriteDriver('norris');
    await tester.pumpAndSettle();
    expect(find.text('Lando Norris'), findsOneWidget);
    expect(find.text('McLaren'), findsOneWidget);
    expect(constructorAccent('mclaren'), const Color(0xffff8700));
  });
}
