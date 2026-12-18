import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/providers/f2_standings.dart';
import 'package:gridline/core/models/f2_season.dart';
import 'package:gridline/core/models/roster.dart';

void main() {
  test('F2 roster matches bundled standings', () {
    final data = F2Standings();
    for (final id in f2Roster.keys) {
      expect(data.resultF2(id), f2Results[id]);
    }
    expect(weekends.length, 14);
    data.dispose();
  });
  test('F2 table reads rank, name and final points only', () {
    const page =
        '<table><tr><th><span>1</span><span><span></span>Campos Racing</span></th><td>12</td><td>388</td></tr></table>';
    expect(parseF2(page, 1), {'Campos Racing': 388});
    expect(() => parseF2(page, 11), throwsFormatException);
    expect(() => parseF2('Offline', 1), throwsFormatException);
  });
}
