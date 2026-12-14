import 'package:flutter/material.dart';

import '../core/database/app_database.dart';
import '../core/notifications/reminder_coordinator.dart';
import '../core/settings/app_settings_store.dart';
import '../features/products/application/products_controller.dart';

/// Provides foundation services to the widget tree without a heavy DI framework.
class AppScope extends InheritedWidget {
  const AppScope({
    required this.database,
    required this.settings,
    required this.products,
    required this.refresh,
    this.reminders,
    required super.child,
    super.key,
  });

  final AppDatabase database;
  final AppSettingsStore settings;
  final ProductsController products;
  final ReminderCoordinator? reminders;
  final VoidCallback refresh;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return database != oldWidget.database ||
        settings != oldWidget.settings ||
        products != oldWidget.products ||
        reminders != oldWidget.reminders;
  }
}
