import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProProvider extends ChangeNotifier {
  static const String _proKey = 'is_pro_unlocked';
  static const String _proUnlockDate = 'pro_unlock_date';

  bool _isPro = false;
  DateTime? _unlockDate;

  bool get isPro => _isPro;
  DateTime? get unlockDate => _unlockDate;

  Future<void> loadProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool(_proKey) ?? false;
    final dateStr = prefs.getString(_proUnlockDate);
    if (dateStr != null) {
      _unlockDate = DateTime.tryParse(dateStr);
    }
    notifyListeners();
  }

  Future<void> unlockPro() async {
    _isPro = true;
    _unlockDate = DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
    await prefs.setString(_proUnlockDate, _unlockDate!.toIso8601String());
    notifyListeners();
  }

  Future<void> lockPro() async {
    _isPro = false;
    _unlockDate = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_proKey);
    await prefs.remove(_proUnlockDate);
    notifyListeners();
  }

  /// Check if a feature is available
  bool isFeatureAvailable(ProFeature feature) {
    if (feature.freeFeatures) return true;
    return _isPro;
  }
}

enum ProFeature {
  // Free features
  basicStandings,
  upcomingRace,
  basicDriverProfiles,
  standardWidgets,
  basicNews,

  // PRO features
  advancedStatistics,
  premiumWidgetDesigns,
  unlimitedWidgetCustomization,
  historicalComparisons,
  advancedNotifications,
  adFreeExperience,
  raceWeekendPro,
  newsPro,
  customThemes,
  driverComparison;

  bool get freeFeatures {
    switch (this) {
      case ProFeature.basicStandings:
      case ProFeature.upcomingRace:
      case ProFeature.basicDriverProfiles:
      case ProFeature.standardWidgets:
      case ProFeature.basicNews:
        return true;
      default:
        return false;
    }
  }

  String get label {
    switch (this) {
      case ProFeature.basicStandings:
        return 'Basic Standings';
      case ProFeature.upcomingRace:
        return 'Upcoming Race';
      case ProFeature.basicDriverProfiles:
        return 'Driver Profiles';
      case ProFeature.standardWidgets:
        return 'Standard Widgets';
      case ProFeature.basicNews:
        return 'Basic News';
      case ProFeature.advancedStatistics:
        return 'Advanced Statistics';
      case ProFeature.premiumWidgetDesigns:
        return 'Premium Widgets';
      case ProFeature.unlimitedWidgetCustomization:
        return 'Widget Customization';
      case ProFeature.historicalComparisons:
        return 'Historical Data';
      case ProFeature.advancedNotifications:
        return 'Smart Notifications';
      case ProFeature.adFreeExperience:
        return 'Ad-Free';
      case ProFeature.raceWeekendPro:
        return 'Race Weekend PRO';
      case ProFeature.newsPro:
        return 'News PRO';
      case ProFeature.customThemes:
        return 'Custom Themes';
      case ProFeature.driverComparison:
        return 'Driver Comparison';
    }
  }

  String get description {
    switch (this) {
      case ProFeature.basicStandings:
        return 'Live driver & constructor standings';
      case ProFeature.upcomingRace:
        return 'Next race countdown and info';
      case ProFeature.basicDriverProfiles:
        return 'Driver numbers, teams, and points';
      case ProFeature.standardWidgets:
        return 'Home screen widgets';
      case ProFeature.basicNews:
        return 'F1 news from official sources';
      case ProFeature.advancedStatistics:
        return 'Qualifying vs race pace, head-to-head stats, career analytics';
      case ProFeature.premiumWidgetDesigns:
        return 'Exclusive premium widget layouts';
      case ProFeature.unlimitedWidgetCustomization:
        return 'Custom colors, backgrounds, layouts';
      case ProFeature.historicalComparisons:
        return 'Previous seasons, cross-year comparisons';
      case ProFeature.advancedNotifications:
        return 'Session reminders, personalized alerts';
      case ProFeature.adFreeExperience:
        return 'Clean experience without any ads';
      case ProFeature.raceWeekendPro:
        return 'Full weekend schedule, session results, personalized countdowns';
      case ProFeature.newsPro:
        return 'Bookmarks, advanced filters, driver/team news';
      case ProFeature.customThemes:
        return 'Custom gradients, typography, accent colors';
      case ProFeature.driverComparison:
        return 'Compare any two drivers side-by-side';
    }
  }

  IconData get icon {
    switch (this) {
      case ProFeature.basicStandings:
        return Icons.leaderboard;
      case ProFeature.upcomingRace:
        return Icons.event;
      case ProFeature.basicDriverProfiles:
        return Icons.person;
      case ProFeature.standardWidgets:
        return Icons.widgets;
      case ProFeature.basicNews:
        return Icons.article;
      case ProFeature.advancedStatistics:
        return Icons.analytics;
      case ProFeature.premiumWidgetDesigns:
        return Icons.auto_awesome;
      case ProFeature.unlimitedWidgetCustomization:
        return Icons.palette;
      case ProFeature.historicalComparisons:
        return Icons.history;
      case ProFeature.advancedNotifications:
        return Icons.notifications_active;
      case ProFeature.adFreeExperience:
        return Icons.block;
      case ProFeature.raceWeekendPro:
        return Icons.schedule;
      case ProFeature.newsPro:
        return Icons.bookmark;
      case ProFeature.customThemes:
        return Icons.color_lens;
      case ProFeature.driverComparison:
        return Icons.compare_arrows;
    }
  }
}
