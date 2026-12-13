import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/screens/duel_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('All championship drivers have two distinct, decodable race portraits',
      () async {
    final drivers =
        jsonDecode(await rootBundle.loadString('assets/standings_2026.json'))
            as List;
    final ids = drivers.map((d) => d['Driver']['driverId'] as String).toList();
    final files = <String>{};
    for (final id in ids) {
      for (final onLeft in [true, false]) {
        final path = DuelPortrait.asset(id, onLeft: onLeft)!;
        expect(files.add(path), isTrue);
        expect(path, endsWith(onLeft ? '_left.webp' : '_right.webp'));
        final bytes = await rootBundle.load(path);
        final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
        final frame = await codec.getNextFrame();
        expect(frame.image.width, greaterThanOrEqualTo(400));
        expect(frame.image.width, frame.image.height);
        frame.image.dispose();
        codec.dispose();
      }
    }
    expect(DuelPortrait.asset('arvid_lindblad', onLeft: true),
        DuelPortrait.asset('lindblad', onLeft: true));
    expect(DuelPortrait.asset('rafael_camara', onLeft: false),
        DuelPortrait.asset('camara', onLeft: false));
    expect(DuelPortrait.asset('ryo_hirakawa', onLeft: true),
        DuelPortrait.asset('hirakawa', onLeft: true));
    expect(DuelPortrait.asset('unknown', onLeft: true), isNull);
  });
}
