import 'dart:math';
import 'driver_record.dart';

const dailyCount = 5;
const answerPoints = 10;

class QuizQuestion {
  final DriverRecord record;
  final List<String> options;
  String get answer => record.drivers.single;
  QuizQuestion(this.record, this.options);
}

/// Shuffle a deck once per cycle so records don't repeat on successive days.
class DailyQuiz {
  DailyQuiz(List<DriverRecord> records)
      : deck = records
            .where((r) => !r.group && r.year == null && r.drivers.length == 1)
            .toList();
  final List<DriverRecord> deck;
  late final names = deck.map((r) => r.drivers.single).toSet().toList();

  List<QuizQuestion> forDay(int day) {
    final days = deck.length ~/ dailyCount;
    final order = deck.toList()..shuffle(Random(day ~/ days));
    final offset = (day % days) * dailyCount;
    final rng = Random(day);
    return [
      for (final record in order.skip(offset).take(dailyCount))
        _question(record, rng)
    ];
  }

  QuizQuestion _question(DriverRecord record, Random rng) {
    final answer = record.drivers.single;
    final others = names.where((n) => n != answer).toList()..shuffle(rng);
    return QuizQuestion(record, [answer, ...others.take(3)]..shuffle(rng));
  }
}
