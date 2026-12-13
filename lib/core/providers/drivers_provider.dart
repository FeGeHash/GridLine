import '../models/roster.dart';
import 'package:flutter/material.dart';
import '../api/jolpica_api.dart';
import '../models/driver.dart';

class DriversProvider extends ChangeNotifier {
  final JolpicaApi _api = JolpicaApi();
  List<Driver> _drivers = [];
  bool _isLoading = false;

  List<Driver> get drivers => _drivers;
  bool get isLoading => _isLoading;

  Future<void> loadDrivers({String season = 'current'}) async {
    _isLoading = true;
    notifyListeners();

    _drivers = await _api.getDrivers(season: season);

    _isLoading = false;
    notifyListeners();
  }

  /// Get a driver by their Ergast driverId
  Driver? getDriverById(String driverId) {
    try {
      return _drivers.firstWhere((d) => d.driverId == driverId);
    } catch (_) {
      return rosterDriver(driverId);
    }
  }

  List<Driver> get primaryDrivers =>
      _drivers.where((d) => d.constructorId != null).toList();

  List<Driver> get reserveDrivers =>
      _drivers.where((d) => d.constructorId == null).toList();
}
