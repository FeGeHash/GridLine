import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/theme_data.dart';
import '../theme/dashboard.dart';

class ThemeProvider extends ChangeNotifier {
  GridLineTheme _currentTheme = GridLineTheme.carbonRed;

  GridLineTheme get currentTheme => _currentTheme;

  bool classic = false;
  Future<void> setClassic(bool value) async {
    classic = value;
    notifyListeners();
    await (await SharedPreferences.getInstance())
        .setBool('classicDashboard.v2', value);
  }

  bool followTeam = false;
  String? fixedTeam;
  Color? accentFor(String? team) =>
      constructorAccent(followTeam ? team : fixedTeam);
  Future<void> setFollowTeam(bool value) async {
    followTeam = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('followTeam', value);
  }

  Future<void> setTeamColor(String team) async {
    fixedTeam = team;
    await setFollowTeam(false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fixedTeam', team);
  }

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    classic = prefs.getBool('classicDashboard.v2') ?? false;
    followTeam = prefs.getBool('followTeam') ?? false;
    fixedTeam = prefs.getString('fixedTeam');
    final themeName = prefs.getString('theme') ?? 'carbonRed';
    _currentTheme = GridLineTheme.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => GridLineTheme.carbonRed,
    );
    notifyListeners();
  }

  Future<void> setTheme(GridLineTheme theme) async {
    _currentTheme = theme;
    fixedTeam = null;
    await setFollowTeam(false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fixedTeam');
    await prefs.setString('theme', theme.name);
  }
}
