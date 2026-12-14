import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing_port.dart';

/// Play Billing / StoreKit adapter via `in_app_purchase`.
class PlayBillingClient implements BillingPort {
  PlayBillingClient({InAppPurchase? iap})
    : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final _controller = StreamController<List<BillingPurchaseUpdate>>.broadcast();

  bool _listening = false;

  void _ensureListening() {
    if (_listening) return;
    _listening = true;
    _subscription = _iap.purchaseStream.listen((purchases) {
      _controller.add(purchases.map(_mapPurchase).toList(growable: false));
    });
  }

  @override
  Future<bool> isAvailable() => _iap.isAvailable();

  @override
  Future<BillingProduct?> queryProProduct(String productId) async {
    final available = await isAvailable();
    if (!available) return null;

    final response = await _iap.queryProductDetails({productId});
    if (response.error != null || response.productDetails.isEmpty) {
      return null;
    }
    final details = response.productDetails.first;
    return BillingProduct(
      id: details.id,
      title: details.title,
      description: details.description,
      priceLabel: details.price,
      raw: details,
    );
  }

  @override
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates {
    _ensureListening();
    return _controller.stream;
  }

  @override
  Future<bool> buy(BillingProduct product) async {
    _ensureListening();
    final details = product.raw;
    if (details is! ProductDetails) return false;
    return _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
    );
  }

  @override
  Future<void> restorePurchases() async {
    _ensureListening();
    await _iap.restorePurchases();
  }

  @override
  Future<void> completePurchase(BillingPurchaseUpdate purchase) async {
    final raw = purchase.raw;
    if (raw is PurchaseDetails && raw.pendingCompletePurchase) {
      await _iap.completePurchase(raw);
    }
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }

  BillingPurchaseUpdate _mapPurchase(PurchaseDetails details) {
    final status = switch (details.status) {
      PurchaseStatus.pending => BillingPurchaseStatus.pending,
      PurchaseStatus.purchased => BillingPurchaseStatus.purchased,
      PurchaseStatus.restored => BillingPurchaseStatus.restored,
      PurchaseStatus.error => BillingPurchaseStatus.error,
      PurchaseStatus.canceled => BillingPurchaseStatus.canceled,
    };
    return BillingPurchaseUpdate(
      productId: details.productID,
      status: status,
      purchaseId: details.purchaseID,
      errorMessage: details.error?.message,
      raw: details,
    );
  }
}
