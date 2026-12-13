import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../api/jolpica_api.dart';
import '../models/standing.dart';

class StandingsProvider extends ChangeNotifier {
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
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _api.getDriverStandings(season: season),
      _api.getConstructorStandings(season: season),
    ]);

    _driverStandings = results[0] as List<DriverStanding>;
    if (_driverStandings.isEmpty &&
        (season == '2026' ||
            (season == 'current' && DateTime.now().year == 2026))) {
      // Official final classification, https://www.formula1.com/en/results/2026/drivers
      final snapshot =
          await rootBundle.loadString('assets/standings_2026.json');
      _driverStandings = (jsonDecode(snapshot) as List)
          .map((row) => DriverStanding.fromJson(row))
          .toList();
    }
    _constructorStandings = results[1] as List<ConstructorStanding>;

    _isLoading = false;
    notifyListeners();
  }
}
