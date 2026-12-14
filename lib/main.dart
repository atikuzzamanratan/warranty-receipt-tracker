import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/monetization/entitlement_cache.dart';
import 'core/monetization/entitlement_service.dart';
import 'core/monetization/play_billing_client.dart';
import 'core/notifications/flutter_reminder_notifications.dart';
import 'core/notifications/reminder_coordinator.dart';
import 'core/settings/app_settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Ads must not block launch — failures are ignored.
  try {
    await MobileAds.instance.initialize();
  } catch (_) {}

  final prefs = await SharedPreferences.getInstance();
  final database = AppDatabase();
  final settings = AppSettingsStore(prefs);
  final reminders = ReminderCoordinator(
    notifications: FlutterReminderNotifications(),
  );
  final entitlements = EntitlementService(
    cache: EntitlementCache(prefs),
    billing: PlayBillingClient(),
  );

  runApp(
    WarrantyKeeperApp(
      database: database,
      settings: settings,
      reminders: reminders,
      entitlements: entitlements,
    ),
  );
}
