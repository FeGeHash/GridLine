import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/theme_data.dart';

class ThemeProvider extends ChangeNotifier {
  GridLineTheme _currentTheme = GridLineTheme.carbonRed;
  
  GridLineTheme get currentTheme => _currentTheme;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeName = prefs.getString('theme') ?? 'carbonRed';
    _currentTheme = GridLineTheme.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => GridLineTheme.carbonRed,
    );
    notifyListeners();
  }

  Future<void> setTheme(GridLineTheme theme) async {
    _currentTheme = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme.name);
    notifyListeners();
  }
}
