import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/database/app_database.dart';
import '../core/monetization/ads_bootstrap.dart';
import '../core/monetization/entitlement_service.dart';
import '../core/notifications/reminder_coordinator.dart';
import '../core/settings/app_settings_store.dart';
import '../features/products/application/products_controller.dart';
import '../features/products/data/drift_product_repository.dart';
import '../features/reminders/presentation/reminder_copy.dart';
import '../l10n/app_localizations.dart';
import 'app_scope.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class WarrantyKeeperApp extends StatefulWidget {
  const WarrantyKeeperApp({
    required this.database,
    required this.settings,
    this.products,
    this.reminders,
    this.entitlements,
    this.router,
    super.key,
  });

  final AppDatabase database;
  final AppSettingsStore settings;
  final ProductsController? products;
  final ReminderCoordinator? reminders;
  final EntitlementService? entitlements;
  final GoRouter? router;

  @override
  State<WarrantyKeeperApp> createState() => _WarrantyKeeperAppState();
}

class _WarrantyKeeperAppState extends State<WarrantyKeeperApp>
    with WidgetsBindingObserver {
  late final GoRouter _router = widget.router ?? createAppRouter();
  late final ReminderCoordinator? _reminders = widget.reminders;
  late final EntitlementService? _entitlements = widget.entitlements;
  late final ProductsController _products =
      widget.products ??
      ProductsController(
        DriftProductRepository(widget.database),
        reminders: _reminders,
        entitlements: _entitlements,
      );

  bool _reminderSyncScheduled = false;

  /// Rebuild theme/locale. Optionally reschedule reminders (locale/time/offsets).
  void _refresh({bool syncReminders = false}) {
    setState(() {});
    if (syncReminders) {
      _scheduleReminderSync();
    }
  }

  void _scheduleReminderSync() {
    if (_reminderSyncScheduled) return;
    _reminderSyncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _reminderSyncScheduled = false;
      await _syncReminderConfig();
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // After first paint: billing cache is already usable; heavy work is deferred.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_bootstrapAfterFirstFrame());
    });
  }

  Future<void> _bootstrapAfterFirstFrame() async {
    // Cached Pro flag paints immediately; Play / AdMob / tz stay off the open path.
    try {
      await _entitlements?.initialize();
    } catch (_) {}

    _applyReminderCopyAndTime();

    // Let Home finish its first DB paint before heavy plugins wake up.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    AdsBootstrap.start();

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    try {
      await _reminders?.initialize();
      await _products.reconcileReminders();
    } catch (_) {
      // Offline / plugin failures must not block the app.
    }
  }

  void _applyReminderCopyAndTime() {
    if (!mounted) return;
    final locale =
        widget.settings.localeOverride ??
        Localizations.maybeLocaleOf(context) ??
        const Locale('en');
    final l10n = lookupAppLocalizations(locale);
    _products.setReminderCopyBuilder(({
      required productName,
      required daysBeforeExpiry,
    }) {
      return reminderNotificationCopy(
        l10n: l10n,
        productName: productName,
        daysBeforeExpiry: daysBeforeExpiry,
      );
    });
    _reminders?.applyLocalTime(
      hour: widget.settings.reminderHour,
      minute: widget.settings.reminderMinute,
    );
  }

  Future<void> _syncReminderConfig() async {
    if (!mounted) return;
    _applyReminderCopyAndTime();
    try {
      await _reminders?.initialize();
      await _products.reconcileReminders();
    } catch (_) {
      // Offline / plugin failures must not block the app.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleReminderSync();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.products == null) {
      _products.dispose();
    }
    if (widget.entitlements == null) {
      _entitlements?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      database: widget.database,
      settings: widget.settings,
      products: _products,
      reminders: _reminders,
      entitlements: _entitlements,
      refresh: _refresh,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: widget.settings.themeMode,
        locale: widget.settings.localeOverride,
        routerConfig: _router,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}
