import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warranty_keeper/core/monetization/billing_port.dart';
import 'package:warranty_keeper/core/monetization/entitlement_cache.dart';
import 'package:warranty_keeper/core/monetization/entitlement_service.dart';
import 'package:warranty_keeper/core/monetization/free_tier_limit_exception.dart';

class FakeBilling implements BillingPort {
  FakeBilling({this.available = true, this.product});

  bool available;
  BillingProduct? product;
  final controller = StreamController<List<BillingPurchaseUpdate>>.broadcast();
  int restoreCount = 0;
  int buyCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<BillingProduct?> queryProProduct(String productId) async => product;

  @override
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates => controller.stream;

  @override
  Future<bool> buy(BillingProduct product) async {
    buyCount++;
    controller.add([
      BillingPurchaseUpdate(
        productId: product.id,
        status: BillingPurchaseStatus.purchased,
        purchaseId: 'p1',
      ),
    ]);
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    restoreCount++;
  }

  @override
  Future<void> completePurchase(BillingPurchaseUpdate purchase) async {}

  @override
  Future<void> dispose() async {
    await controller.close();
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<EntitlementService> build({
    FakeBilling? billing,
    int freeProductLimit = 2,
    int freeAttachmentLimit = 1,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final service = EntitlementService(
      cache: EntitlementCache(prefs),
      billing: billing ?? FakeBilling(),
      freeProductLimit: freeProductLimit,
      freeAttachmentLimitPerProduct: freeAttachmentLimit,
      productId: 'pro.test',
    );
    await service.initialize();
    return service;
  }

  test('free tier enforces product and attachment limits', () async {
    final service = await build();
    expect(service.canCreateProduct(0), isTrue);
    expect(service.canCreateProduct(2), isFalse);
    expect(service.canAddAttachment(0), isTrue);
    expect(service.canAddAttachment(1), isFalse);
    expect(
      () => service.ensureCanCreateProduct(2),
      throwsA(isA<FreeTierLimitException>()),
    );
  });

  test('purchase update unlocks pro and removes limits', () async {
    final billing = FakeBilling(
      product: const BillingProduct(
        id: 'pro.test',
        title: 'Pro',
        description: 'Pro',
        priceLabel: '\$4.99',
        raw: 'raw',
      ),
    );
    final service = await build(billing: billing);
    expect(service.isPro, isFalse);
    expect(service.showAds, isTrue);

    await service.buyPro();
    await Future<void>.delayed(Duration.zero);

    expect(service.isPro, isTrue);
    expect(service.showAds, isFalse);
    expect(service.canCreateProduct(100), isTrue);
    expect(billing.buyCount, 1);
  });

  test('billing unavailable keeps app usable on free tier', () async {
    final service = await build(billing: FakeBilling(available: false));
    expect(service.billingAvailable, isFalse);
    expect(service.isPro, isFalse);
    expect(await service.buyPro(), isFalse);
    expect(service.lastError, 'billing_unavailable');
  });

  test('cached pro survives service recreate', () async {
    final prefs = await SharedPreferences.getInstance();
    await EntitlementCache(prefs).setPro(isPro: true, source: 'test');
    final service = EntitlementService(
      cache: EntitlementCache(prefs),
      billing: FakeBilling(available: false),
    );
    expect(service.isPro, isTrue);
    expect(service.showAds, isFalse);
  });
}
