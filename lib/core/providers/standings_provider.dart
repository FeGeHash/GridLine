import 'package:flutter/material.dart';
import '../api/jolpica_api.dart';
import '../models/standing.dart';

class StandingsProvider extends ChangeNotifier {
  final JolpicaApi _api = JolpicaApi();
  List<DriverStanding> _driverStandings = [];
  List<ConstructorStanding> _constructorStandings = [];
  bool _isLoading = false;

  List<DriverStanding> get driverStandings => _driverStandings;
  List<ConstructorStanding> get constructorStandings => _constructorStandings;
  bool get isLoading => _isLoading;

  Future<void> loadStandings({String season = 'current'}) async {
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _api.getDriverStandings(season: season),
      _api.getConstructorStandings(season: season),
    ]);

    _driverStandings = results[0] as List<DriverStanding>;
    _constructorStandings = results[1] as List<ConstructorStanding>;

    _isLoading = false;
    notifyListeners();
  }
}
