import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/models/driver_record.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/screens/records_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Every offline entry has drivers, a mark and a linked source', () async {
    final all = await DriverRecord.load();
    expect(all.where((r) => r.year == null), hasLength(297));
    expect(all.where((r) => r.year != null), hasLength(20));
    expect(all.expand((r) => r.drivers).toSet(), hasLength(102));
    for (final r in all) {
      expect(r.title, isNotEmpty);
      expect(r.value, isNotEmpty);
      expect(r.drivers, isNotEmpty);
      expect(r.drivers.toSet(), hasLength(r.drivers.length));
      expect(r.drivers.any((n) => n.contains(RegExp('[0-9]'))), isFalse);
      final url = Uri.parse(r.source);
      expect(url.scheme, 'https');
      expect(
          url.host, r.year == null ? 'en.wikipedia.org' : 'www.formula1.com');
      expect(r.year != null || url.fragment.isNotEmpty, isTrue);
    }
    final titles = all.singleWhere((r) => r.title == 'Drivers’ titles');
    expect(
        titles.drivers, containsAll(['Lewis Hamilton', 'Michael Schumacher']));
    expect(titles.value, '7');
    expect(
        all
            .singleWhere((r) => r.title == 'Winning streak' && r.year == null)
            .includes('max_verstappen'),
        true);
    for (final id in ['perez', 'hulkenberg', 'bearman', 'sainz', 'antonelli']) {
      expect(all.any((r) => r.includes(id)), true, reason: id);
    }
  });
  testWidgets('Free catalog follows favorite and supports search and history',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final favorites = FavoritesProvider();
    await favorites.setFavoriteDriver('hamilton');
    await t.binding.setSurfaceSize(const Size(340, 720));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: favorites),
      ChangeNotifierProvider(create: (_) => StandingsProvider()),
      ChangeNotifierProvider(create: (_) => DriversProvider()),
    ], child: const MaterialApp(home: RecordsScreen())));
    await t.runAsync(() async {
      await DriverRecord.load();
    });
    await t.pumpAndSettle();
    expect(find.text('Lewis Hamilton'), findsWidgets);
    await t.tap(find.text('History'));
    await t.pumpAndSettle();
    expect(find.text('92 wins'), findsOneWidget);
    await t.tap(find.text('All drivers'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'hulkenberg');
    await t.pumpAndSettle();
    expect(find.text('Nico Hülkenberg'), findsWidgets);
    await t.tap(find.text('My favorite'));
    await t.pumpAndSettle();
    await favorites.setFavoriteDriver('gasly');
    await t.pumpAndSettle();
    expect(find.textContaining('No sourced entries'), findsOneWidget);
    await favorites.setFavoriteDriver(null);
    await t.pumpAndSettle();
    expect(find.text('Select driver'), findsOneWidget);
  });
}
