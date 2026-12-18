import 'package:gridline/core/services/home_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/providers/favorites_provider.dart';
import 'package:gridline/core/providers/news_provider.dart';
import 'package:gridline/core/providers/races_provider.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/providers/standings_provider.dart';
import 'package:gridline/screens/widget_studio.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Board backgrounds persist independently', () {
    final draft = WidgetDesign();
    draft.images['0'] = 'ring.png';
    draft.images['1'] = 'monaco.webp';
    draft.images['2'] = 'clear';
    draft.images['3'] = 'teams/ferrari_car.webp';
    final restored = WidgetDesign.read({...draft.toJson(), 'tiles': []});
    expect(restored.images, draft.images);
    expect(restored.backdrop(0), isA<AssetImage>());
    expect(restored.backdrop(2), isNull);
    expect(restored.backdrop(3),
        const AssetImage('assets/images/teams/ferrari_car.webp'));
  });
  testWidgets(
      'Only Pro can edit, move items between boards and restore saved layouts',
      (tester) async {
    tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(homeChannel, (call) async => null);
    SharedPreferences.setMockInitialValues({});
    final layouts = LayoutStore();
    await layouts.load();
    final pro = ProProvider();
    await tester.binding.setSurfaceSize(const Size(390, 850));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: layouts),
          ChangeNotifierProvider.value(value: pro),
          ChangeNotifierProvider(create: (_) => StandingsProvider()),
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider(create: (_) => NewsProvider()),
          ChangeNotifierProvider(create: (_) => RacesProvider()),
        ],
        child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(),
            home: const WidgetStudio())));
    await tester.pumpAndSettle();
    expect(find.byType(LayoutBoard), findsNothing);
    await pro.unlockDevMode();
    await tester.pumpAndSettle();
    final boards = find.byType(LayoutBoard);
    expect(boards, findsNWidgets(2));
    final start = tester.getCenter(boards.first);
    await tester.dragFrom(start, tester.getCenter(boards.last) - start);
    await tester.pumpAndSettle();
    final draft = tester.widget<LayoutBoard>(boards.first).design;
    expect(draft.tiles.first.board, 1);
    await tester.ensureVisible(find.text('Add widget'));
    await tester.tap(find.text('Add widget'));
    await tester.pumpAndSettle();
    expect(draft.count, 3);
    await tester.ensureVisible(find.text('Add widget'));
    await tester.tap(find.text('Add widget'));
    await tester.pumpAndSettle();
    expect(draft.count, 4);
    await layouts.save('Race', draft);
    final restored = LayoutStore();
    await restored.load();
    expect(restored.design!.tiles.first.board, 1);
    expect(restored.design!.count, 4);
    await restored.save(null);
    expect(restored.design, isNull);
    expect(restored.layouts.containsKey('Race'), isTrue);
    await restored.save(null, null, 'Race');
    final afterDelete = LayoutStore();
    await afterDelete.load();
    expect(afterDelete.layouts, isEmpty);
    await pro.lockPro();
    await tester.pumpAndSettle();
    expect(boards, findsNothing);
  });
}
