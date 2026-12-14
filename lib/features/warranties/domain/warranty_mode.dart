/// How warranty coverage is recorded for a product.
enum WarrantyMode {
  /// Expiry is calculated from purchase date + duration.
  duration,

  /// User entered an explicit expiry date.
  manualExpiry,

  /// Product has no warranty.
  none,

  /// Warranty terms are unknown / not entered.
  unknown,
}
