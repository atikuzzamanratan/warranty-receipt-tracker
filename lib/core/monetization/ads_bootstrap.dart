import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Initializes AdMob off the critical launch path.
///
/// Banners should wait until [ready] is true before loading an ad.
abstract final class AdsBootstrap {
  static final ValueNotifier<bool> ready = ValueNotifier(false);
  static bool _started = false;

  /// Fire-and-forget; safe to call multiple times.
  static void start() {
    if (_started) return;
    _started = true;
    // Ignore return; callers listen to [ready].
    ensureInitialized();
  }

  static Future<void> ensureInitialized() async {
    if (ready.value) return;
    try {
      await MobileAds.instance.initialize();
      ready.value = true;
    } catch (_) {
      // Ads are optional — app must open without them.
      ready.value = false;
    }
  }
}
