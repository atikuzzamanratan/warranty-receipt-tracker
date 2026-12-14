/// Temporary commercial baselines for Phase 8 — confirm before Play release.
abstract final class MonetizationConfig {
  /// Free-tier max product records (not finalized).
  static const int freeProductLimit = 25;

  /// Free-tier max attachments per product (not finalized).
  static const int freeAttachmentLimitPerProduct = 5;

  /// Play Billing non-consumable product id (create in Play Console before release).
  static const String proProductId = 'com.lokojtech.warrantykeeper.pro';

  /// Google sample AdMob app id — replace before production.
  static const String admobAndroidAppId =
      'ca-app-pub-3940256099942544~3347511713';

  /// Google sample Android banner unit — replace before production.
  static const String admobAndroidBannerUnitId =
      'ca-app-pub-3940256099942544/6300978111';
}
