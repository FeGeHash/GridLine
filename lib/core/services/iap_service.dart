import 'package:shared_preferences/shared_preferences.dart';

/// In-App Purchase service (stub for web/desktop)
/// On Android: integrates with Google Play Billing
/// On web/desktop: IAP not available, PRO unlocked via dev mode
class IAPService {
  static final IAPService _instance = IAPService._internal();
  factory IAPService() => _instance;
  IAPService._internal();

  bool _isAvailable = false;
  void Function(String)? onError;

  bool get isAvailable => _isAvailable;
  String? get monthlyProduct => null;
  String? get yearlyProduct => null;
  String? get lifetimeProduct => null;

  Future<void> initialize() async {
    _isAvailable = false;
  }

  Future<bool> purchaseMonthly() async => false;
  Future<bool> purchaseYearly() async => false;
  Future<bool> purchaseLifetime() async => false;
  Future<void> restorePurchases() async {}

  Future<Map<String, String?>> getSavedPurchase() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'productId': prefs.getString('iap_last_product_id'),
      'token': prefs.getString('iap_purchase_token'),
      'date': prefs.getString('iap_purchase_date'),
    };
  }

  void dispose() {}
}
