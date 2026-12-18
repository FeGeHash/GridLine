import 'rewards.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../services/iap_service.dart';

class ProProvider extends ChangeNotifier with WidgetsBindingObserver {
  static const privateBuild = bool.fromEnvironment('GRIDLINE_PRIVATE_PRO');
  static const allowDevUnlock = kDebugMode || privateBuild;
  static const _privateKey = 'gridline.private.pro';
  bool _unlockChanged = false;
  ProProvider({IAPService? store, Rewards? rewards})
      : iap = store ?? IAPService(),
        rewards = rewards ?? Rewards() {
    this.rewards.addListener(_changed);
  }
  final Rewards rewards;
  bool _initialized = false;
  bool get rewardOnly => _active == null && !_dev && rewards.active;
  Future<bool> redeemMonth() async {
    if (isPro || busy || !rewards.ready) return false;
    return rewards.redeem();
  }

  final IAPService iap;
  StreamSubscription<List<PurchaseDetails>>? _stream;
  PurchaseDetails? _active;
 bool paymentPending=false;
  bool _dev = false, busy = false, _closed = false, _again = false;
  String? message;
  Map<String, ProductDetails> products = {};
  bool get isPro => _active != null || _dev || rewards.active;
  bool get isDevUnlock => _dev;
  String? get unlockMethod =>
      _active?.productID ??
      (_dev
          ? 'dev'
          : rewards.active
              ? 'reward'
              : null);
  DateTime? get unlockDate {
    if (rewardOnly) return rewards.activated;
    final ms = int.tryParse(_active?.transactionDate ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  void _changed() {
    if (!_closed) notifyListeners();
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    if (privateBuild) {
      final prefs = await _privatePreferences();
      if (_closed) return;
      if (!_unlockChanged && prefs?.get(_privateKey) == true) {
        _dev = true;
        _changed();
      }
    }
    await rewards.load();
    if (_closed || !iap.supported) return;
    _stream = iap.events.listen((events) {
      if (events.any((p) => p.status == PurchaseStatus.canceled)) {
        message = 'Purchase canceled.';
        _changed();
      } else if (events.any((p) => p.status == PurchaseStatus.error)) {
        message = 'Payment failed. Check Google Play and try again.';
        _changed();
      } else {
        refresh();
      }
    }, onError: (_) {
      message = 'Google Play connection lost. Try again.';
      _changed();
    });
    await refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      rewards.refresh();
      refresh();
    }
  }

  Future<void> refresh({bool restore = false}) async {
    if (_closed || !iap.supported) return;
    if (busy) {
      _again = true;
      return;
    }
    busy = true;
    message = null;
    _changed();
    try {
      final rows = await iap.owned().timeout(const Duration(seconds: 15));
      final valid = rows.where(validOwnership);
      _active =
          valid.where((p) => p.productID.endsWith('lifetime')).firstOrNull ??
              valid.firstOrNull;
      paymentPending=rows.any((p) =>
          plans.containsKey(p.productID) &&
          p.status == PurchaseStatus.pending);
 if(paymentPending) {
        message = 'Payment pending. Google Play will confirm your purchase.';
      } else if (restore) {
        message = _active == null
            ? 'No active purchases on this Google Play account.'
            : 'Purchase restored.';
      }
      _changed();
      for (final p in valid.where((p) => p.pendingCompletePurchase)) {
        await iap.acknowledge(p).timeout(const Duration(seconds: 10));
      }
      if (_active == null)
        products = await iap.products().timeout(const Duration(seconds: 15));
    } catch (_) {
      message =
          'Could not sync with Google Play. Check your connection and retry.';
    } finally {
      _finish();
    }
  }

  Future<void> buy(String id) async {
    final item = products[id];
    if (busy || paymentPending || isPro || item == null) return;
    busy = true;
    message = null;
    _changed();
    try {
      if (!await iap.buy(item).timeout(const Duration(seconds: 30)))
        message = 'Checkout unavailable. Retry or restore purchases.';
    } catch (_) {
      message = 'Could not open Google Play checkout.';
    } finally {
      _finish();
    }
  }

  void _finish() {
    busy = false;
    _changed();
    if (_again) {
      _again = false;
      refresh();
    }
  }

  Future<SharedPreferences?> _privatePreferences() async {
    try {
      return await SharedPreferences.getInstance();
    } on Exception {
      // Local storage failures must not block billing or rewards.
      return null;
    }
  }

  Future<void> unlockDevMode() => _setDevUnlock(true);
  Future<void> lockPro() => _setDevUnlock(false);

  Future<void> _setDevUnlock(bool enabled) async {
    if (!allowDevUnlock) return;
    _unlockChanged = true;
    _dev = enabled;
    _changed();
    if (privateBuild) {
      final prefs = await _privatePreferences();
      await prefs?.setBool(_privateKey, enabled);
    }
  }

  bool isFeatureAvailable(ProFeature f) => f.freeFeatures || isPro;
  @override
  void dispose() {
    _closed = true;
    rewards.dispose();
    WidgetsBinding.instance.removeObserver(this);
    _stream?.cancel();
    super.dispose();
  }
}

enum ProFeature {
  basicStandings,
  upcomingRace,
  basicDriverProfiles,
  standardWidgets,
  basicNews,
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
        return 'Qualifying vs race pace, head-to-head stats';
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
        return 'Full weekend schedule, session results';
      case ProFeature.newsPro:
        return 'Filter by driver, team, race, technical news or driver market';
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
