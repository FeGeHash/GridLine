import 'package:flutter/material.dart';
import '../api/jolpica_api.dart';
import '../models/race.dart';

class RacesProvider extends ChangeNotifier {
  final JolpicaApi _api = JolpicaApi();
  List<Race> _races = [];
  bool _isLoading = false;

  List<Race> get races => _races;
  bool get isLoading => _isLoading;

  Race? get nextRace {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _races.where((r) => r.date.compareTo(today) >= 0).firstOrNull;
  }

  Future<void> loadRaces({String season = 'current'}) async {
    _isLoading = true;
    notifyListeners();

    _races = await _api.getSeasonSchedule(season: season);

    _isLoading = false;
    notifyListeners();
  }

  List<Race> get upcomingRaces {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _races.where((r) => r.date.compareTo(today) >= 0).toList();
  }
}
