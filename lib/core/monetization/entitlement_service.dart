import 'dart:async';

import 'package:flutter/foundation.dart';

import 'billing_port.dart';
import 'entitlement_cache.dart';
import 'free_tier_limit_exception.dart';
import 'monetization_config.dart';

enum EntitlementTier { free, pro }

/// Central free/Pro entitlement + purchase orchestration.
class EntitlementService extends ChangeNotifier {
  EntitlementService({
    required this._cache,
    required this._billing,
    this.productId = MonetizationConfig.proProductId,
    this.freeProductLimit = MonetizationConfig.freeProductLimit,
    this.freeAttachmentLimitPerProduct =
        MonetizationConfig.freeAttachmentLimitPerProduct,
  });

  final EntitlementCache _cache;
  final BillingPort _billing;
  final String productId;
  final int freeProductLimit;
  final int freeAttachmentLimitPerProduct;

  StreamSubscription<List<BillingPurchaseUpdate>>? _purchaseSub;
  BillingProduct? _proProduct;
  bool _billingAvailable = false;
  bool _busy = false;
  String? _lastError;
  bool _initialized = false;

  bool get isPro => _cache.isPro;
  EntitlementTier get tier =>
      isPro ? EntitlementTier.pro : EntitlementTier.free;
  bool get showAds => !isPro;
  bool get billingAvailable => _billingAvailable;
  bool get busy => _busy;
  String? get lastError => _lastError;
  BillingProduct? get proProduct => _proProduct;
  String? get priceLabel => _proProduct?.priceLabel;

  /// Starts billing quietly. Cached Pro status is available immediately;
  /// Play queries / restore run in the background so launch stays fast.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _purchaseSub = _billing.purchaseUpdates.listen(_onPurchases);
    // Paint with cached entitlement first.
    notifyListeners();
    unawaited(_refreshFromStore());
  }

  Future<void> _refreshFromStore() async {
    try {
      _billingAvailable = await _billing.isAvailable();
      if (_billingAvailable) {
        _proProduct = await _billing.queryProProduct(productId);
        await _billing.restorePurchases();
      }
    } catch (e) {
      _billingAvailable = false;
      _lastError = e.toString();
    }
    notifyListeners();
  }

  bool canCreateProduct(int currentProductCount) {
    if (isPro) return true;
    return currentProductCount < freeProductLimit;
  }

  bool canAddAttachment(int currentAttachmentCount) {
    if (isPro) return true;
    return currentAttachmentCount < freeAttachmentLimitPerProduct;
  }

  void ensureCanCreateProduct(int currentProductCount) {
    if (!canCreateProduct(currentProductCount)) {
      throw FreeTierLimitException(
        FreeTierLimitKind.products,
        limit: freeProductLimit,
      );
    }
  }

  void ensureCanAddAttachment(int currentAttachmentCount) {
    if (!canAddAttachment(currentAttachmentCount)) {
      throw FreeTierLimitException(
        FreeTierLimitKind.attachments,
        limit: freeAttachmentLimitPerProduct,
      );
    }
  }

  Future<bool> buyPro() async {
    _lastError = null;
    if (isPro) return true;
    if (!_billingAvailable) {
      _lastError = 'billing_unavailable';
      notifyListeners();
      return false;
    }
    final product = _proProduct ?? await _billing.queryProProduct(productId);
    _proProduct = product;
    if (product == null) {
      _lastError = 'product_unavailable';
      notifyListeners();
      return false;
    }
    _busy = true;
    notifyListeners();
    try {
      return await _billing.buy(product);
    } catch (e) {
      _lastError = e.toString();
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> restorePurchases() async {
    _lastError = null;
    if (!_billingAvailable) {
      _lastError = 'billing_unavailable';
      notifyListeners();
      return;
    }
    _busy = true;
    notifyListeners();
    try {
      await _billing.restorePurchases();
    } catch (e) {
      _lastError = e.toString();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// Test / debug helper — does not replace real billing verification.
  @visibleForTesting
  Future<void> debugSetPro(bool value) {
    return _cache.setPro(isPro: value, source: 'debug').then((_) {
      notifyListeners();
    });
  }

  Future<void> _onPurchases(List<BillingPurchaseUpdate> updates) async {
    var changed = false;
    for (final purchase in updates) {
      if (purchase.productId != productId) continue;
      switch (purchase.status) {
        case BillingPurchaseStatus.purchased:
        case BillingPurchaseStatus.restored:
          await _cache.setPro(isPro: true, source: purchase.status.name);
          await _billing.completePurchase(purchase);
          changed = true;
        case BillingPurchaseStatus.pending:
          _busy = true;
          changed = true;
        case BillingPurchaseStatus.canceled:
          _busy = false;
          changed = true;
        case BillingPurchaseStatus.error:
          _busy = false;
          _lastError = purchase.errorMessage ?? 'purchase_error';
          changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    unawaited(_billing.dispose());
    super.dispose();
  }
}
