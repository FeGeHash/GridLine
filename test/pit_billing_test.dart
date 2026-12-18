import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/services/iap_service.dart';
import 'package:gridline/screens/pit_wall.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class Store extends IAPService {
  @override
  bool get supported => true;
  @override
  Stream<List<PurchaseDetails>> get events => const Stream.empty();
  List<PurchaseDetails> items = [];
  int completed = 0, launched = 0;
  @override
  Future<List<PurchaseDetails>> owned() async => items;
  @override
  Future<Map<String, ProductDetails>> products() async => {
        for (final id in plans.keys)
          id: ProductDetails(
              id: id,
              title: id,
              description: id,
              price: '5 RON',
              rawPrice: 5,
              currencyCode: 'RON')
      };
  @override
  Future<void> acknowledge(PurchaseDetails p) async {
    completed++;
  }

  @override
  Future<bool> buy(ProductDetails item) async {
    launched++;
    return true;
  }
}

PurchaseDetails purchase(String id, PurchaseStatus status) => PurchaseDetails(
    productID: id,
    verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: 'token',
        source: 'google_play'),
    transactionDate: '123',
    status: status)
  ..pendingCompletePurchase = true;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final id in plans.keys) {
    test('Checkout, pending, restore and revocation $id', () async {
      final store = Store();
      final pro = ProProvider(store: store);
      addTearDown(pro.dispose);
      await pro.initialize();
      await pro.buy(id);
      expect(store.launched, 1);
      expect(pro.isPro, false);
      store.items = [
        purchase('other', PurchaseStatus.purchased),
        purchase(id, PurchaseStatus.pending)
      ];
      await pro.refresh();
      expect(pro.isPro, false);
      expect(store.completed, 0);
      expect(pro.paymentPending, true);
      await pro.buy(id);
      expect(store.launched, 1);
      store.items = [purchase(id, PurchaseStatus.purchased)];
      await pro.refresh(restore: true);
      expect(pro.isPro, true);
      expect(store.completed, 1);
      store.items = [];
      await pro.refresh();
      expect(pro.isPro, false);
    });
  }
  testWidgets('Strategy requests equal distances and displays advantage',
      (t) async {
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(pitChannel,
        (call) async {
      expect(call.method, 'strategy');
      for (final key in ['a', 'b']) {
        expect(
            (call.arguments[key] as List)
                .fold<int>(0, (n, s) => n + (s[0] as int)),
            57);
      }
      return [5000.0, 5004.0, 4.0];
    });
    await t.pumpWidget(const MaterialApp(home: PitWall()));
    await t.scrollUntilVisible(find.text('Compare strategies'), 150);
    await t.tap(find.text('Compare strategies'));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -300));
    await t.pumpAndSettle();
    expect(find.text('Plan A faster by 4.00 s'), findsOneWidget);
  });
}
