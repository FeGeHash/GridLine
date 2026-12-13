import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages in-app purchases for Google Play (and App Store)
class IAPService {
  static final IAPService _instance = IAPService._internal();
  factory IAPService() => _instance;
  IAPService._internal();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  bool _isAvailable = false;

  // Product IDs
  static const String monthlyId = 'gridline_pro_monthly';
  static const String yearlyId = 'gridline_pro_yearly';
  static const String lifetimeId = 'gridline_pro_lifetime';

  static const Set<String> _productIds = {
    monthlyId,
    yearlyId,
    lifetimeId,
  };

  // Product details (fetched from store)
  List<ProductDetails> _products = [];
  bool _isLoadingProducts = false;

  // Callbacks
  void Function(List<ProductDetails>)? onProductsLoaded;
  void Function(PurchaseDetails)? onPurchaseUpdated;
  void Function(String)? onError;

  bool get isAvailable => _isAvailable;
  bool get isLoadingProducts => _isLoadingProducts;
  List<ProductDetails> get products => _products;

  ProductDetails? get monthlyProduct =>
      _products.where((p) => p.id == monthlyId).firstOrNull;
  ProductDetails? get yearlyProduct =>
      _products.where((p) => p.id == yearlyId).firstOrNull;
  ProductDetails? get lifetimeProduct =>
      _products.where((p) => p.id == lifetimeId).firstOrNull;

  /// Initialize IAP and listen for purchase updates
  Future<void> initialize() async {
    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) return;

    // Listen to purchase stream
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onError: (error) {
        onError?.call(error.toString());
      },
    );

    // Load products
    await loadProducts();
  }

  /// Load product details from the store
  Future<void> loadProducts() async {
    if (_isLoadingProducts) return;
    _isLoadingProducts = true;

    try {
      final response = await _iap.queryProductDetails(_productIds);

      if (response.error != null) {
        onError?.call(response.error!.message);
        return;
      }

      _products = response.productDetails;
      onProductsLoaded?.call(_products);
    } catch (e) {
      onError?.call(e.toString());
    } finally {
      _isLoadingProducts = false;
    }
  }

  /// Purchase a product
  Future<bool> purchaseProduct(ProductDetails product) async {
    if (!_isAvailable) return false;

    try {
      final purchaseParam = PurchaseParam(productDetails: product);

      if (product.id == lifetimeId) {
        // One-time purchase
        await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      } else {
        // Subscription
        await _iap.buyConsumable(purchaseParam: purchaseParam, autoConsume: false);
      }
      return true;
    } catch (e) {
      onError?.call(e.toString());
      return false;
    }
  }

  /// Purchase monthly subscription
  Future<bool> purchaseMonthly() async {
    final product = monthlyProduct;
    if (product == null) return false;
    return purchaseProduct(product);
  }

  /// Purchase yearly subscription
  Future<bool> purchaseYearly() async {
    final product = yearlyProduct;
    if (product == null) return false;
    return purchaseProduct(product);
  }

  /// Purchase lifetime
  Future<bool> purchaseLifetime() async {
    final product = lifetimeProduct;
    if (product == null) return false;
    return purchaseProduct(product);
  }

  /// Handle purchase updates from the stream
  void _handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          onPurchaseUpdated?.call(purchase);
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // Verify and deliver
          await _verifyAndDeliver(purchase);
          onPurchaseUpdated?.call(purchase);
          break;

        case PurchaseStatus.error:
          onError?.call(purchase.error?.message ?? 'Purchase failed');
          // Don't consume on error
          break;

        case PurchaseStatus.canceled:
          // User cancelled
          break;
      }
    }
  }

  /// Verify purchase and mark as delivered
  Future<void> _verifyAndDeliver(PurchaseDetails purchase) async {
    // In production, verify the purchase server-side with Google's API.
    // For now, we trust the client-side verification (acceptable for dev).
    // Google Play verification: check purchaseToken with your backend.

    if (purchase.pendingCompletePurchase) {
      await _iap.completePurchase(purchase);
    }

    // Store the purchase
    await _savePurchase(purchase);
  }

  /// Save purchase to local storage
  Future<void> _savePurchase(PurchaseDetails purchase) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('iap_last_product_id', purchase.productID);
    await prefs.setString('iap_purchase_token', purchase.purchaseID ?? '');
    await prefs.setString('iap_purchase_date', DateTime.now().toIso8601String());
    await prefs.setString('iap_transaction_id', purchase.transactionDate?.toString() ?? '');
  }

  /// Restore previous purchases (important for Google Play policy)
  Future<void> restorePurchases() async {
    if (!_isAvailable) return;
    await _iap.restorePurchases();
  }

  /// Get saved purchase info
  Future<Map<String, String?>> getSavedPurchase() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'productId': prefs.getString('iap_last_product_id'),
      'token': prefs.getString('iap_purchase_token'),
      'date': prefs.getString('iap_purchase_date'),
      'transactionId': prefs.getString('iap_transaction_id'),
    };
  }

  /// Check if there's an active subscription or lifetime purchase
  Future<bool> hasActivePurchase() async {
    final saved = await getSavedPurchase();
    if (saved['productId'] == null) return false;

    // For subscriptions, you'd check with Google Play Billing API
    // if the subscription is still active. For now, we check locally.
    // In production: verify with your backend using purchaseToken.
    return saved['productId'] != null;
  }

  /// Get the active product type
  Future<String?> getActiveProductType() async {
    final saved = await getSavedPurchase();
    return saved['productId'];
  }

  /// Dispose
  void dispose() {
    _subscription?.cancel();
  }
}
