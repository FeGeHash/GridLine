import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/models/race.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/core/theme/app_theme.dart';
import 'package:gridline/core/theme/theme_data.dart';
import 'package:gridline/widgets/editorial_home.dart';
import 'package:provider/provider.dart';

class _Schedule extends RacesProvider {
  _Schedule(this.items);
  final List<Race> items;
  @override
  List<Race> get races => items;
  @override
  List<Race> get upcomingRaces => items;
}

void main() {
  test('Editorial palette remains the default red theme', () {
    final theme = AppTheme.getThemeData(GridLineTheme.carbonRed);
    expect(theme.scaffoldBackgroundColor, const Color(0xff0d0e0f));
    expect(theme.colorScheme.primary, const Color(0xffd71920));
  });
  testWidgets('Expired race displays end of season rather than zero countdown', (tester) async {
    final race = Race(season: '2020', round: 1, raceName: 'Test GP',
        circuit: Circuit(circuitId: 'monaco', circuitName: 'Monaco'), date: '2020-01-01', time: '12:00:00Z');
    await tester.pumpWidget(ChangeNotifierProvider<RacesProvider>(
      create: (_) => _Schedule([race]),
      child: MaterialApp(theme: AppTheme.getThemeData(GridLineTheme.carbonRed),
        home: const Scaffold(body: EditorialRaceHero()))));
    expect(find.text('END OF SEASON'), findsOneWidget);
    expect(find.text('DAYS'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
