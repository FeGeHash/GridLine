import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../api/jolpica_api.dart';
import '../models/race.dart';

class RacesProvider extends ChangeNotifier {
  final JolpicaApi _api = JolpicaApi();
  List<Race> _races = [];
  bool _isLoading = false;

  List<Race> get races => _races;
  bool get isLoading => _isLoading;

  /// Get the next upcoming race (first race with date >= today)
  Race? get nextRace {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    for (final race in _races) {
      if (race.date.compareTo(today) >= 0) return race;
    }
    // If no future race, return the last one
    return _races.lastOrNull;
  }

  /// Get race by round number
  Race? getRaceByRound(int round) {
    try {
      return _races.firstWhere((r) => r.round == round);
    } catch (_) {
      return null;
    }
  }

  /// Get race by round as string (for navigation)
  Race? getRaceByRoundString(String roundStr) {
    final round = int.tryParse(roundStr);
    if (round == null) return null;
    return getRaceByRound(round);
  }

  Future<void> loadRaces({String season = 'current'}) async {
    if(_isLoading)return;
    _isLoading = true;
    notifyListeners();

    final bundled = season == '2026' ||
        (season == 'current' && DateTime.now().year == 2026);
    if (bundled && _races.isEmpty) {
      final data =
          jsonDecode(await rootBundle.loadString('assets/calendar_2026.json'));
      _races = (data['MRData']['RaceTable']['Races'] as List)
          .map((r) => Race.fromJson(r))
          .toList();
      notifyListeners();
    }
    final fresh = await _api.getSeasonSchedule(season: season);
    if (fresh.isNotEmpty) _races = fresh;

    _isLoading = false;
    notifyListeners();
  }

  List<Race> get upcomingRaces {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _races.where((r) => r.date.compareTo(today) >= 0).toList();
  }

  List<Race> get pastRaces {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _races.where((r) => r.date.compareTo(today) < 0).toList();
  }
}
