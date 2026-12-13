import '../services/home_widget.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/iap_service.dart';

class ProProvider extends ChangeNotifier {
  static const String _proKey = 'is_pro_unlocked';
  static const String _proUnlockDate = 'pro_unlock_date';
  static const String _proUnlockMethod = 'pro_unlock_method';

  bool _isPro = false;
  DateTime? _unlockDate;
  String? _unlockMethod;
  final IAPService _iap = IAPService();

  bool get isPro => _isPro;
  DateTime? get unlockDate => _unlockDate;
  String? get unlockMethod => _unlockMethod;
  bool get isDevUnlock => _unlockMethod == 'dev';
  IAPService get iap => _iap;

  Future<void> initialize() async {
    await loadProStatus();
    try { await _iap.initialize(); } catch (_) {}
    _iap.onError = (e) => debugPrint('IAP: $e');
    notifyListeners();
  }

  Future<void> loadProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool(_proKey) ?? false;
    _unlockMethod = prefs.getString(_proUnlockMethod);
    final d = prefs.getString(_proUnlockDate);
    if (d != null) _unlockDate = DateTime.tryParse(d);
  }

  Future<void> unlockDevMode() async {
    _isPro = true;
    _unlockDate = DateTime.now();
    _unlockMethod = 'dev';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
    await prefs.setString(_proUnlockDate, _unlockDate!.toIso8601String());
    await prefs.setString(_proUnlockMethod, 'dev');
    notifyListeners();
  }

  Future<void> lockPro() async {
    _isPro = false;
    _unlockDate = null;
    _unlockMethod = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_proKey);
    await clearHomeWidget();
    await prefs.remove(_proUnlockDate);
    await prefs.remove(_proUnlockMethod);
    notifyListeners();
  }

  bool isFeatureAvailable(ProFeature f) => f.freeFeatures || _isPro;

  @override
  void dispose() { _iap.dispose(); super.dispose(); }
}

enum ProFeature {
  basicStandings, upcomingRace, basicDriverProfiles, standardWidgets, basicNews,
  advancedStatistics, premiumWidgetDesigns, unlimitedWidgetCustomization,
  historicalComparisons, advancedNotifications, adFreeExperience,
  raceWeekendPro, newsPro, customThemes, driverComparison;

  bool get freeFeatures {
    switch (this) {
      case ProFeature.basicStandings: case ProFeature.upcomingRace:
      case ProFeature.basicDriverProfiles: case ProFeature.standardWidgets:
      case ProFeature.basicNews: return true;
      default: return false;
    }
  }

  String get label {
    switch (this) {
      case ProFeature.basicStandings: return 'Basic Standings';
      case ProFeature.upcomingRace: return 'Upcoming Race';
      case ProFeature.basicDriverProfiles: return 'Driver Profiles';
      case ProFeature.standardWidgets: return 'Standard Widgets';
      case ProFeature.basicNews: return 'Basic News';
      case ProFeature.advancedStatistics: return 'Advanced Statistics';
      case ProFeature.premiumWidgetDesigns: return 'Premium Widgets';
      case ProFeature.unlimitedWidgetCustomization: return 'Widget Customization';
      case ProFeature.historicalComparisons: return 'Historical Data';
      case ProFeature.advancedNotifications: return 'Smart Notifications';
      case ProFeature.adFreeExperience: return 'Ad-Free';
      case ProFeature.raceWeekendPro: return 'Race Weekend PRO';
      case ProFeature.newsPro: return 'News PRO';
      case ProFeature.customThemes: return 'Custom Themes';
      case ProFeature.driverComparison: return 'Driver Comparison';
    }
  }

  String get description {
    switch (this) {
      case ProFeature.basicStandings: return 'Live driver & constructor standings';
      case ProFeature.upcomingRace: return 'Next race countdown and info';
      case ProFeature.basicDriverProfiles: return 'Driver numbers, teams, and points';
      case ProFeature.standardWidgets: return 'Home screen widgets';
      case ProFeature.basicNews: return 'F1 news from official sources';
      case ProFeature.advancedStatistics: return 'Qualifying vs race pace, head-to-head stats';
      case ProFeature.premiumWidgetDesigns: return 'Exclusive premium widget layouts';
      case ProFeature.unlimitedWidgetCustomization: return 'Custom colors, backgrounds, layouts';
      case ProFeature.historicalComparisons: return 'Previous seasons, cross-year comparisons';
      case ProFeature.advancedNotifications: return 'Session reminders, personalized alerts';
      case ProFeature.adFreeExperience: return 'Clean experience without any ads';
      case ProFeature.raceWeekendPro: return 'Full weekend schedule, session results';
      case ProFeature.newsPro: return 'Filter by driver, team, race, technical news or driver market';
      case ProFeature.customThemes: return 'Custom gradients, typography, accent colors';
      case ProFeature.driverComparison: return 'Compare any two drivers side-by-side';
    }
  }

  IconData get icon {
    switch (this) {
      case ProFeature.basicStandings: return Icons.leaderboard;
      case ProFeature.upcomingRace: return Icons.event;
      case ProFeature.basicDriverProfiles: return Icons.person;
      case ProFeature.standardWidgets: return Icons.widgets;
      case ProFeature.basicNews: return Icons.article;
      case ProFeature.advancedStatistics: return Icons.analytics;
      case ProFeature.premiumWidgetDesigns: return Icons.auto_awesome;
      case ProFeature.unlimitedWidgetCustomization: return Icons.palette;
      case ProFeature.historicalComparisons: return Icons.history;
      case ProFeature.advancedNotifications: return Icons.notifications_active;
      case ProFeature.adFreeExperience: return Icons.block;
      case ProFeature.raceWeekendPro: return Icons.schedule;
      case ProFeature.newsPro: return Icons.bookmark;
      case ProFeature.customThemes: return Icons.color_lens;
      case ProFeature.driverComparison: return Icons.compare_arrows;
    }
  }
}
