import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

const plans = {
  'gridline_pro_monthly': 'Monthly',
  'gridline_pro_yearly': 'Yearly',
  'gridline_pro_lifetime': 'Lifetime',
};

bool validOwnership(PurchaseDetails p) =>
    plans.containsKey(p.productID) &&
    (p.status == PurchaseStatus.purchased ||
        p.status == PurchaseStatus.restored) &&
    p.verificationData.source == 'google_play' &&
    p.verificationData.serverVerificationData.isNotEmpty;

class IAPService {
  InAppPurchase get play => InAppPurchase.instance;
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Stream<List<PurchaseDetails>> get events => play.purchaseStream;

  Future<Map<String, ProductDetails>> products() async {
    final response = await play.queryProductDetails(plans.keys.toSet());
    final result = <String, ProductDetails>{};
    for (final item
        in response.productDetails.whereType<GooglePlayProductDetails>()) {
      final i = item.subscriptionIndex;
      if (!plans.containsKey(item.id) ||
          (i == null) != item.id.endsWith('lifetime')) continue;
      if (i != null &&
          item.productDetails.subscriptionOfferDetails![i].offerId != null)
        continue;
      result[item.id] = item;
    }
    return result;
  }

  Future<bool> buy(ProductDetails item) => play.buyNonConsumable(
      purchaseParam: GooglePlayPurchaseParam(
          productDetails: item,
          offerToken: (item as GooglePlayProductDetails).offerToken));

  Future<List<PurchaseDetails>> owned() async {
    if (!await play.isAvailable()) throw StateError('Play unavailable');
    final result = await play
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (result.error != null) throw StateError('Ownership lookup failed');
    return result.pastPurchases;
  }

  Future<void> acknowledge(PurchaseDetails p) => play.completePurchase(p);
}
