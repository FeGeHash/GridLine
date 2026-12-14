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
