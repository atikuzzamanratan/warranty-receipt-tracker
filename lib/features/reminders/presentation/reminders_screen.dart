import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/notifications/reminder_notification_port.dart';
import '../../../core/notifications/reminder_permission_status.dart';
import '../../../core/notifications/reminder_planner.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/application/products_controller.dart';
import '../../products/presentation/category_icons.dart';
import '../../warranties/domain/calendar_date.dart';
import 'reminder_copy.dart';

enum _ReminderFilter { all, soon, month, later }

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen>
    with WidgetsBindingObserver, RouteAware {
  ProductsController? _controller;
  late Future<_RemindersView> _future;
  ModalRoute<void>? _route;
  _ReminderFilter _filter = _ReminderFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) {
        appRouteObserver.unsubscribe(this);
      }
      _route = route;
      if (route is PageRoute) {
        appRouteObserver.subscribe(this, route);
      }
    }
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
    if (_route != null) {
      appRouteObserver.unsubscribe(this);
    }
    _controller?.removeListener(_reload);
    super.dispose();
  }

  @override
  void didPopNext() {
    _reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _reload();
    }
  }

  void _reload() {
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final next = _load();
    setState(() => _future = next);
    await next;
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

  List<ScheduledReminder> _applyFilter(List<ScheduledReminder> all) {
    final now = DateTime.now();
    return all.where((r) {
      final daysUntil = r.fireAt.difference(now).inDays;
      return switch (_filter) {
        _ReminderFilter.all => true,
        _ReminderFilter.soon => daysUntil <= 7,
        _ReminderFilter.month => daysUntil > 7 && daysUntil <= 30,
        _ReminderFilter.later => daysUntil > 30,
      };
    }).toList(growable: false);
  }

  List<_ReminderSection> _group(List<ScheduledReminder> items) {
    final now = DateTime.now();
    final week = <ScheduledReminder>[];
    final month = <ScheduledReminder>[];
    final further = <ScheduledReminder>[];
    for (final r in items) {
      final daysUntil = r.fireAt.difference(now).inDays;
      if (daysUntil <= 7) {
        week.add(r);
      } else if (daysUntil <= 30) {
        month.add(r);
      } else {
        further.add(r);
      }
    }
    final l10n = AppLocalizations.of(context);
    return [
      if (week.isNotEmpty)
        _ReminderSection(title: l10n.remindersSectionThisWeek, items: week),
      if (month.isNotEmpty)
        _ReminderSection(title: l10n.remindersSectionThisMonth, items: month),
      if (further.isNotEmpty)
        _ReminderSection(title: l10n.remindersSectionFurther, items: further),
    ];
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
          final filtered = _applyFilter(view.upcoming);
          final sections = _filter == _ReminderFilter.all
              ? _group(filtered)
              : [
                  if (filtered.isNotEmpty)
                    _ReminderSection(title: null, items: filtered),
                ];

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: ScreenInsets.scroll(context: context),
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final entry in [
                      (_ReminderFilter.all, l10n.remindersFilterAll),
                      (_ReminderFilter.soon, l10n.remindersFilterSoon),
                      (_ReminderFilter.month, l10n.remindersFilterMonth),
                      (_ReminderFilter.later, l10n.remindersFilterLater),
                    ]) ...[
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(entry.$2),
                          selected: _filter == entry.$1,
                          onSelected: (_) => setState(() => _filter = entry.$1),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (view.upcoming.isEmpty)
                Text(l10n.remindersEmpty)
              else if (filtered.isEmpty)
                Text(l10n.remindersFilterEmpty)
              else
                ...sections.expand((section) {
                  return [
                    if (section.title != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 8),
                        child: Text(
                          section.title!,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ],
                    ...section.items.map(
                      (reminder) => _ReminderCard(
                        reminder: reminder,
                        dateFormat: dateFormat,
                        timeFormat: timeFormat,
                        onTap: () => context.push(
                          AppRoutes.productDetails(reminder.productId),
                        ),
                      ),
                    ),
                  ];
                }),
            ],
            ),
          );
        },
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.reminder,
    required this.dateFormat,
    required this.timeFormat,
    required this.onTap,
  });

  final ScheduledReminder reminder;
  final DateFormat dateFormat;
  final DateFormat timeFormat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final daysUntil = reminder.fireAt.difference(DateTime.now()).inDays;
    final urgencyColor = daysUntil <= 7
        ? scheme.errorContainer
        : daysUntil <= 30
        ? scheme.tertiaryContainer
        : scheme.secondaryContainer;
    final urgencyOn = daysUntil <= 7
        ? scheme.onErrorContainer
        : daysUntil <= 30
        ? scheme.onTertiaryContainer
        : scheme.onSecondaryContainer;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryIconBadge(categoryId: reminder.categoryId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.productName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.event_outlined,
                            size: 16,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${dateFormat.format(reminder.fireAt)} · '
                              '${timeFormat.format(reminder.fireAt)}',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: urgencyColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              l10n.remindersOffsetBadge(
                                reminder.daysBeforeExpiry,
                              ),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: urgencyOn,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (daysUntil >= 0)
                            Text(
                              daysUntil == 0
                                  ? l10n.remindersFilterSoon
                                  : l10n.daysRemaining(daysUntil),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReminderSection {
  const _ReminderSection({required this.title, required this.items});

  final String? title;
  final List<ScheduledReminder> items;
}

class _RemindersView {
  const _RemindersView({required this.permission, required this.upcoming});

  final ReminderPermissionStatus permission;
  final List<ScheduledReminder> upcoming;
}
