import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/notifications/reminder_notification_port.dart';
import '../../../core/notifications/reminder_permission_status.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/application/products_controller.dart';
import '../../warranties/domain/calendar_date.dart';
import 'reminder_copy.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with WidgetsBindingObserver {
  ProductsController? _controller;
  late Future<_RemindersView> _future;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = AppScope.of(context).products;
    if (!identical(_controller, controller)) {
      _controller?.removeListener(_reload);
      _controller = controller;
      _controller!.addListener(_reload);
      _future = _load();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.removeListener(_reload);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _controller?.reconcileReminders();
      _reload();
    }
  }

  void _reload() {
    if (!mounted) return;
    setState(() => _future = _load());
  }

  Future<_RemindersView> _load() async {
    final l10n = AppLocalizations.of(context);
    final products = await _controller!.listProducts();
    final reminders = _controller!.reminders;
    final permission = reminders == null
        ? ReminderPermissionStatus.unsupported
        : await reminders.permissionStatus();
    final upcoming = ReminderPlanner.plan(
      products: products,
      today: CalendarDate.today(),
      copyBuilder: ({required productName, required daysBeforeExpiry}) {
        return reminderNotificationCopy(
          l10n: l10n,
          productName: productName,
          daysBeforeExpiry: daysBeforeExpiry,
        );
      },
    );
    return _RemindersView(permission: permission, upcoming: upcoming);
  }

  Future<void> _requestPermission() async {
    final reminders = _controller?.reminders;
    if (reminders == null) return;
    await reminders.requestPermission();
    await _controller?.reconcileReminders();
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    final timeFormat = DateFormat.jm(
      Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: FutureBuilder<_RemindersView>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return Center(child: Text(l10n.loadingLabel));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: FilledButton(
                onPressed: _reload,
                child: Text(l10n.retryAction),
              ),
            );
          }

          final view = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (view.permission != ReminderPermissionStatus.granted &&
                  view.permission != ReminderPermissionStatus.unsupported) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.remindersPermissionTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          view.permission == ReminderPermissionStatus.denied ||
                                  view.permission ==
                                      ReminderPermissionStatus.permanentlyDenied
                              ? l10n.remindersPermissionDenied
                              : l10n.remindersPermissionBody,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _requestPermission,
                          child: Text(l10n.remindersPermissionAllow),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                l10n.remindersUpcomingTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.remindersReliabilityNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (view.upcoming.isEmpty)
                Text(l10n.remindersEmpty)
              else
                ...view.upcoming.map(
                  (reminder) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(reminder.productName),
                    subtitle: Text(
                      '${dateFormat.format(reminder.fireAt)} · '
                      '${timeFormat.format(reminder.fireAt)}\n'
                      '${l10n.remindersDaysBefore(reminder.daysBeforeExpiry)}',
                    ),
                    isThreeLine: true,
                    onTap: () => context.push(
                      AppRoutes.productDetails(reminder.productId),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RemindersView {
  const _RemindersView({required this.permission, required this.upcoming});

  final ReminderPermissionStatus permission;
  final List<ScheduledReminder> upcoming;
}
