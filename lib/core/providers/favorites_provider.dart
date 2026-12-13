import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  String? _favoriteDriverId;
  String? _favoriteConstructorId;

  String? get favoriteDriverId => _favoriteDriverId;
  String? get favoriteConstructorId => _favoriteConstructorId;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteDriverId = prefs.getString('favoriteDriverId');
    _favoriteConstructorId = prefs.getString('favoriteConstructorId');
    notifyListeners();
  }

  Future<void> setFavoriteDriver(String? driverId) async {
    _favoriteDriverId = driverId;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('driverNewsSince') && prefs.getString('favoriteDriverId') != driverId) {
      await prefs.setInt('driverNewsSince',DateTime.now().millisecondsSinceEpoch);
      await prefs.remove('seenNews');
    }
    if (driverId != null) {
      await prefs.setString('favoriteDriverId', driverId);
    } else {
      await prefs.remove('favoriteDriverId');
    }
    notifyListeners();
  }

  Future<void> setFavoriteConstructor(String? constructorId) async {
    _favoriteConstructorId = constructorId;
    final prefs = await SharedPreferences.getInstance();
    if (constructorId != null) {
      await prefs.setString('favoriteConstructorId', constructorId);
    } else {
      await prefs.remove('favoriteConstructorId');
    }
    notifyListeners();
  }
}
