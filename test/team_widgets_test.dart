import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridline/core/models/standing.dart';
import 'package:gridline/core/providers/drivers_provider.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/screens/widget_studio.dart';
import 'package:gridline/screens/widgets_screen.dart';
import 'package:gridline/widgets/launcher_publisher.dart';
import 'package:gridline/widgets/pin_button.dart';
import 'package:gridline/widgets/team_driver_card.dart';

class _Standings extends StandingsProvider {
  @override
  final driverStandings =
      (jsonDecode(File('assets/standings_2026.json').readAsStringSync())
              as List)
          .map((d) => DriverStanding.fromJson(d))
          .toList();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Widget app(Widget home) => MultiProvider(providers: [
        ChangeNotifierProvider(create: (_) => LayoutStore()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => ProProvider()),
        ChangeNotifierProvider(create: (_) => RacesProvider()),
        ChangeNotifierProvider(create: (_) => DriversProvider()),
        ChangeNotifierProvider<StandingsProvider>(create: (_) => _Standings()),
      ], child: MaterialApp(home: home));
  test('Team colors match the driver independent of the app theme', () {
    expect(
        teamCardColor('max_verstappen', null, null), const Color(0xff4779ff));
    expect(teamCardColor('norris', 'mclaren', null), const Color(0xffff8700));
    expect(teamCardColor('leclerc', null, 'Ferrari'), const Color(0xffef192a));
  });
  testWidgets(
      'Free previews follow favorites and only Pro shows team pin buttons',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 1100));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(app(const WidgetsScreen()));
    await t.pump();
    final context = t.element(find.byType(WidgetsScreen));
    final pins = find.byWidgetPredicate((w) =>
        w is PinButton && TeamCardStyle.values.any((s) => s.key == w.widgetId));
    expect(find.text('Unlock team widgets'), findsOneWidget);
    expect(pins, findsNothing);
    expect(find.textContaining(RegExp('VERSTAPPEN', caseSensitive: false)),
        findsAtLeastNWidgets(2));
    await context.read<FavoritesProvider>().setFavoriteDriver('norris');
    await t.pump();
    expect(find.textContaining(RegExp('NORRIS', caseSensitive: false)),
        findsAtLeastNWidgets(2));
    await context.read<ProProvider>().unlockDevMode();
    await t.pump();
    expect(pins, findsNWidgets(2));
    expect(find.text('Unlock team widgets'), findsNothing);
    for (final theme in [
      'Heritage',
      'Timing',
      'Velocity',
      'Career',
      'Original',
      'Halo'
    ]) {
      await t.tap(find.widgetWithText(ChoiceChip, theme));
      await t.pumpAndSettle();
      if (theme == 'Career') {
        final card = find.byType(TeamDriverCard);
        expect(card, findsOneWidget);
        for (final stat in [
          'WINS',
          'POLES',
          'PODIUMS',
          'STARTS',
          '14',
          '20',
          '51',
          '174'
        ]) {
          expect(find.descendant(of: card, matching: find.text(stat)),
              findsOneWidget);
        }
        await context.read<FavoritesProvider>().setFavoriteDriver('leclerc');
        await t.pump();
        for (final stat in ['9', '27', '56', '194']) {
          expect(find.descendant(of: card, matching: find.text(stat)),
              findsOneWidget);
        }
      }
      expect(
          t.widgetList<PinButton>(pins).map((w) => w.widgetId),
          orderedEquals(TeamCardStyle.values
              .where((s) => s.collection == theme)
              .map((s) => s.key)));
    }
  });
  testWidgets('Publisher renders team cards only during Pro access', (t) async {
    await t.pumpWidget(app(const Scaffold(body: LauncherPublisher())));
    final pro = t.element(find.byType(LauncherPublisher)).read<ProProvider>();
    Future<void> render() async {
      await t.pump();
      await t.pump(const Duration(milliseconds: 360));
    }

    await render();
    expect(find.byType(TeamDriverCard), findsNothing);
    await pro.unlockDevMode();
    await render();
    expect(find.byType(TeamDriverCard), findsNWidgets(11));
    await pro.lockPro();
    await render();
    expect(find.byType(TeamDriverCard), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
