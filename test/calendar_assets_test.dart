import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gridline/screens/calendar_screen.dart';

void main() {
  testWidgets('Every calendar layout and host flag decodes offline',
      (tester) async {
    expect(circuitFlags.length, greaterThanOrEqualTo(23));
    await tester.runAsync(() async {
      for (final path in [
        for (final id in circuitFlags.keys) 'assets/images/circuits/$id.svg',
        for (final code in circuitFlags.values.toSet())
          'assets/flags/$code.svg',
      ]) {
        final data = await SvgAssetLoader(path).loadBytes(null);
        expect(data.lengthInBytes, greaterThan(0), reason: path);
      }
    });
  });
}
