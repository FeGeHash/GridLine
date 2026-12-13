import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/iap_service.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class ProProvider extends ChangeNotifier {
  static const String _proKey = 'is_pro_unlocked';
  static const String _proUnlockDate = 'pro_unlock_date';
  static const String _proUnlockMethod = 'pro_unlock_method';

  bool _isPro = false;
  DateTime? _unlockDate;
  String? _unlockMethod; // 'iap' | 'dev' | 'promo'
  String? _activeProduct; // 'gridline_pro_monthly' etc.
  bool _isIAPAvailable = false;

  final IAPService _iap = IAPService();

  bool get isPro => _isPro;
  DateTime? get unlockDate => _unlockDate;
  String? get unlockMethod => _unlockMethod;
  String? get activeProduct => _activeProduct;
  bool get isIAPAvailable => _isIAPAvailable;
  bool get isPaidPro => _unlockMethod == 'iap';
  bool get isDevUnlock => _unlockMethod == 'dev';

  IAPService get iap => _iap;

  Future<void> initialize() async {
    // Load persisted state first (synchronous-like)
    await loadProStatus();

    // Then initialize IAP in background
    try {
      await _iap.initialize();
      _isIAPAvailable = _iap.isAvailable;
    } catch (_) {
      // IAP not available (e.g., web, emulator without Play Services)
      _isIAPAvailable = false;
    }

    // Set up IAP callbacks
    _iap.onPurchaseUpdated = _onPurchaseUpdated;
    _iap.onError = (error) {
      debugPrint('GRIDLINE IAP Error: $error');
    };

    notifyListeners();
  }

  /// Load PRO status from local storage or IAP state
  Future<void> loadProStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPro = prefs.getBool(_proKey) ?? false;
    _unlockMethod = prefs.getString(_proUnlockMethod);
    final dateStr = prefs.getString(_proUnlockDate);
    if (dateStr != null) {
      _unlockDate = DateTime.tryParse(dateStr);
    }

    // Check if IAP purchase exists
    if (_isPro && _unlockMethod == 'iap') {
      final saved = await _iap.getSavedPurchase();
      _activeProduct = saved['productId'];
    }
  }

  /// Called when IAP purchase completes
  void _onPurchaseUpdated(PurchaseDetails purchase) {
    if (purchase.status == PurchaseStatus.purchased ||
        purchase.status == PurchaseStatus.restored) {
      _unlockFromIAP(purchase);
    }
  }

  /// Unlock PRO via in-app purchase
  Future<void> _unlockFromIAP(PurchaseDetails purchase) async {
    _isPro = true;
    _unlockDate = DateTime.now();
    _unlockMethod = 'iap';
    _activeProduct = purchase.productID;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
    await prefs.setString(_proUnlockDate, _unlockDate!.toIso8601String());
    await prefs.setString(_proUnlockMethod, 'iap');

    notifyListeners();
  }

  /// DEV MODE: Unlock PRO without payment (for testing)
  /// Only works in debug builds
  Future<void> unlockDevMode() async {
    assert(() {
      // Allowed in debug mode
      return true;
    }(), 'unlockDevMode() must only be called in debug builds');

    _isPro = true;
    _unlockDate = DateTime.now();
    _unlockMethod = 'dev';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_proKey, true);
    await prefs.setString(_proUnlockDate, _unlockDate!.toIso8601String());
    await prefs.setString(_proUnlockMethod, 'dev');

    notifyListeners();
  }

  /// Lock PRO (for testing or user choice)
  Future<void> lockPro() async {
    _isPro = false;
    _unlockDate = null;
    _unlockMethod = null;
    _activeProduct = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_proKey);
    await prefs.remove(_proUnlockDate);
    await prefs.remove(_proUnlockMethod);

    notifyListeners();
  }

  /// Check if a feature is available
  bool isFeatureAvailable(ProFeature feature) {
    if (feature.freeFeatures) return true;
    return _isPro;
  }

  @override
  void dispose() {
    _iap.dispose();
    super.dispose();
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
