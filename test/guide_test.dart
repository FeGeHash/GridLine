import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/screens/guide.dart';
import 'package:gridline/screens/article_viewer_screen.dart';

void main() {
  test('reader allows secure pages only', () {
    expect(validArticle('https://www.bbc.com/sport'), isTrue);
    for (final url in [
      'http://example.org',
      'intent://test',
      'javascript:void(0)',
      'https:///',
      'https://user@example.com'
    ]) {
      expect(validArticle(url), isFalse);
    }
  });
  testWidgets('tutorial advances on a narrow phone and closes', (tester) async {
    tester.view.physicalSize = const Size(320, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => TextButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                        builder: (_) => const GuideScreen(Guide.tour))),
                child: const Text('Start')))));
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    for (final step in steps) {
      expect(find.text(step.$1), findsOneWidget);
      await tester.tap(find.text(step == steps.last ? 'Done' : 'Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Start'), findsOneWidget);
  });
  testWidgets('FAQ expands and policy scrolls', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: GuideScreen(Guide.faq)));
    await tester.tap(find.text(faq.first.$1));
    await tester.pumpAndSettle();
    expect(find.text(faq.first.$2), findsOneWidget);
    await tester
        .pumpWidget(const MaterialApp(home: GuideScreen(Guide.privacy)));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -1800));
    await tester.pumpAndSettle();
    expect(find.text('Questions'), findsOneWidget);
  });
}
