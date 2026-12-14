/// Platform boundary for Play Billing / StoreKit style purchases.
abstract class BillingPort {
  Future<bool> isAvailable();

  /// Query the Pro product; null when unavailable or not found.
  Future<BillingProduct?> queryProProduct(String productId);

  /// Emits purchase updates (including restores).
  Stream<List<BillingPurchaseUpdate>> get purchaseUpdates;

  Future<bool> buy(BillingProduct product);

  Future<void> restorePurchases();

  Future<void> completePurchase(BillingPurchaseUpdate purchase);

  Future<void> dispose();
}

class BillingProduct {
  const BillingProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    required this.raw,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;

  /// Opaque platform product object for [BillingPort.buy].
  final Object raw;
}

enum BillingPurchaseStatus { pending, purchased, restored, error, canceled }

class BillingPurchaseUpdate {
  const BillingPurchaseUpdate({
    required this.productId,
    required this.status,
    required this.purchaseId,
    this.errorMessage,
    this.raw,
  });

  final String productId;
  final BillingPurchaseStatus status;
  final String? purchaseId;
  final String? errorMessage;
  final Object? raw;
}
