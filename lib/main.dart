import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/database/app_database.dart';
import 'core/notifications/flutter_reminder_notifications.dart';
import 'core/notifications/reminder_coordinator.dart';
import 'core/settings/app_settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  final settings = await AppSettingsStore.create();
  final reminders = ReminderCoordinator(
    notifications: FlutterReminderNotifications(),
  );

  runApp(
    WarrantyKeeperApp(
      database: database,
      settings: settings,
      reminders: reminders,
    ),
  );
}
