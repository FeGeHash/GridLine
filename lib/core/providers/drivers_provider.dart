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

  List<Driver> get primaryDrivers =>
      _drivers.where((d) => d.constructorId != null).toList();

  List<Driver> get reserveDrivers =>
      _drivers.where((d) => d.constructorId == null).toList();
}
