import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/daily_quiz.dart';
import '../models/race.dart';

const passPrice = 1000;
const predictionMultiplier = 10;

DateTime oneMonthAfter(DateTime instant) {
  final start = instant.toUtc();
  final last = DateTime.utc(start.year, start.month + 2, 0).day;
  return DateTime.utc(
      start.year,
      start.month + 1,
      min(start.day, last),
      start.hour,
      start.minute,
      start.second,
      start.millisecond,
      start.microsecond);
}

/// Device-local beta rewards. Each mutation saves progress and its credit together.
class Rewards extends ChangeNotifier {
  Rewards({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;
  final DateTime Function() _clock;
  DateTime get now => _clock().toUtc();
  int get day => now.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  static const storageKey = 'gridline.rewards.v1';
  Map<String, dynamic> _data = {};
  SharedPreferences? _prefs;
  Timer? _timer;
  bool _closed = false, _writing = false;
  bool get ready => _prefs != null;
  bool failed = false;
  int get balance => _data['balance'] ?? 0;
  bool get clockBehind => day < (_data['day'] ?? 0);
  List<String> get answers =>
      _data['day'] == day ? List<String>.from(_data['answers']) : [];
  int get todayPoints => _data['day'] == day ? (_data['todayPoints'] ?? 0) : 0;
  DateTime? get activated => DateTime.tryParse(_data['activated'] ?? '');
  DateTime? get expires => activated == null ? null : oneMonthAfter(activated!);
  bool get active =>
      activated != null && !now.isBefore(activated!) && now.isBefore(expires!);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_closed) return;
      final data = jsonDecode(prefs.getString(storageKey) ?? '{}')
          as Map<String, dynamic>;
      _data = data;
      _prefs = prefs;
      failed = false;
    } catch (_) {
      failed = true;
    }
    refresh();
  }

  void refresh() {
    if (_closed) return;
    _timer?.cancel();
    final time = now;
    final midnight = DateTime.utc(time.year, time.month, time.day + 1);
    final next = active && expires!.isBefore(midnight) ? expires! : midnight;
    _timer = Timer(next.difference(time), refresh);
    notifyListeners();
  }

  Future<void> _commit(Map<String, dynamic> changes) async {
    if (!ready || _closed || _writing) throw StateError('Rewards unavailable');
    _writing = true;
    try {
      final updated = {..._data, ...changes};
      if (!await _prefs!.setString(storageKey, jsonEncode(updated)))
        throw StateError('Write failed');
      _data = updated;
    } finally {
      _writing = false;
    }
    refresh();
  }

  Future<bool> answer(
      int quizDay, int index, QuizQuestion question, String choice) async {
    final picks = answers;
    if (quizDay != day ||
        clockBehind ||
        index != picks.length ||
        index >= dailyCount ||
        !question.options.contains(choice) ||
        _writing) return false;
    final earned = choice == question.answer ? answerPoints : 0;
    await _commit({
      'day': day,
      'answers': [...picks, choice],
      'todayPoints': todayPoints + earned,
      'balance': balance + earned
    });
    return true;
  }

  Future<bool> redeem() async {
    if (_writing || active || balance < passPrice || clockBehind) return false;
    await _commit(
        {'balance': balance - passPrice, 'activated': now.toIso8601String()});
    return true;
  }

  String _key(Race race) => 'round.${race.season}.${race.round}';
  List<String>? saved(Race race) {
    final picks = _data[_key(race)]?['picks'];
    return picks == null ? null : List<String>.from(picks);
  }

  int? awarded(Race race) => _data[_key(race)]?['earned'];
  bool open(Race race) {
    final start = race.qualifyingDateTime;
    final raceStart = race.raceDateTime;
    return start != null &&
        raceStart != null &&
        start.isBefore(raceStart) &&
        now.isBefore(start) &&
        awarded(race) == null &&
        !clockBehind;
  }

  Future<bool> save(Race race, List<String> picks) async {
    if (!open(race) ||
        picks.length != 4 ||
        picks.skip(1).toSet().length != 3 ||
        picks.any((p) => p.isEmpty)) return false;
    await _commit({
      _key(race): {
        'picks': List<String>.of(picks),
        'savedAt': now.toIso8601String()
      }
    });
    return true;
  }

  /// Only the pre-qualifying entry can be settled, never the editable practice picks.
  Future<int?> settle(
      Race race, Future<int> Function(List<String>) score) async {
    final key = _key(race);
    final entry = _data[key];
    final picks = saved(race);
    final qualifying = race.qualifyingDateTime;
    final start = race.raceDateTime;
    if (picks == null ||
        awarded(race) != null ||
        qualifying == null ||
        start == null ||
        now.isBefore(start) ||
        !DateTime.parse(entry['savedAt']).isBefore(qualifying)) return null;
    final points = await score(picks);
    if (points < 0 || points > 12 || _writing || !identical(_data[key], entry))
      return null;
    final earned = points * predictionMultiplier;
    await _commit({
      key: {...entry as Map, 'earned': earned},
      'balance': balance + earned
    });
    return earned;
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    super.dispose();
  }
}
