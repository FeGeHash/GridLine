import 'dart:convert';
import '../services/career_sync.dart';
import 'package:flutter/services.dart';
import 'f2_standings.dart';
import '../api/jolpica_api.dart';
import '../models/standing.dart';

class StandingsProvider extends F2Standings {
  final career = CareerSync();
  bool _ended = false;
  Future<void> refreshCareer() => career.refresh(() {
        if (!_ended) notifyListeners();
      });
  @override
  void dispose() {
    _ended = true;
    super.dispose();
  }

  final JolpicaApi _api = JolpicaApi();
  List<DriverStanding> _driverStandings = [];
  List<ConstructorStanding> _constructorStandings = [];
  bool _isLoading = false;

  List<DriverStanding> get driverStandings => _driverStandings;
  List<DriverStanding> get driverStandingsTop5 => _driverStandings.length >= 5
      ? _driverStandings.sublist(0, 5)
      : _driverStandings;
  List<ConstructorStanding> get constructorStandings => _constructorStandings;
  bool get isLoading => _isLoading;

  /// Get championship position for a driver (1-based), returns null if not found
  int? getDriverStandingPosition(String driverId) {
    final idx = _driverStandings.indexWhere((s) => s.driverId == driverId);
    return idx >= 0 ? idx + 1 : null;
  }

  Future<void> loadStandings({String season = 'current'}) async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    // Make the first-run driver picker usable while live standings load.
    final bundled = season == '2026' ||
        (season == 'current' && DateTime.now().year == 2026);
    if (bundled && _driverStandings.isEmpty) {
      final snapshot =
          await rootBundle.loadString('assets/standings_2026.json');
      _driverStandings = (jsonDecode(snapshot) as List)
          .map((r) => DriverStanding.fromJson(r))
          .toList();
      notifyListeners();
    }
    final results = await Future.wait([
      _api.getDriverStandings(season: season),
      _api.getConstructorStandings(season: season),
    ]);

    final live = results[0] as List<DriverStanding>;
    if (live.isNotEmpty) _driverStandings = live;
    final teams = results[1] as List<ConstructorStanding>;
    if (teams.isNotEmpty) _constructorStandings = teams;

    _isLoading = false;
    notifyListeners();
  }
}
