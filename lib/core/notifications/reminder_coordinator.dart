import '../../features/products/domain/product.dart';
import '../../features/warranties/domain/calendar_date.dart';
import '../../features/warranties/domain/reminder_schedule.dart';
import 'reminder_ids.dart';
import 'reminder_notification_port.dart';
import 'reminder_permission_status.dart';
import 'reminder_planner.dart';

/// Schedules / cancels / reconciles product warranty reminders.
class ReminderCoordinator {
  ReminderCoordinator({
    required this._notifications,
    this.hour = ReminderPlanner.defaultHour,
    this.minute = ReminderPlanner.defaultMinute,
  });

  final ReminderNotificationPort _notifications;
  int hour;
  int minute;

  ReminderNotificationPort get notifications => _notifications;

  void applyLocalTime({required int hour, required int minute}) {
    this.hour = hour.clamp(0, 23);
    this.minute = minute.clamp(0, 59);
  }

  Future<void> initialize() => _notifications.initialize();

  Future<ReminderPermissionStatus> permissionStatus() =>
      _notifications.permissionStatus();

  Future<ReminderPermissionStatus> requestPermission() =>
      _notifications.requestPermission();

  Future<void> cancelProduct(String productId, {List<int>? offsets}) async {
    final days = offsets ?? ReminderSchedule.defaultOffsetsDays;
    await _notifications.cancelIds(ReminderIds.forProduct(productId, days));
  }

  Future<void> syncProduct(
    Product product, {
    required ReminderCopyBuilder copyBuilder,
    CalendarDate? today,
    DateTime Function()? clock,
  }) async {
    await cancelProduct(product.id, offsets: product.reminderOffsetsDays);
    if (!product.reminderEnabled) return;

    final status = await permissionStatus();
    if (status != ReminderPermissionStatus.granted) return;

    final planned = ReminderPlanner.plan(
      products: [product],
      today: today ?? CalendarDate.today(),
      copyBuilder: copyBuilder,
      clock: clock,
      hour: hour,
      minute: minute,
    );
    for (final reminder in planned) {
      await _notifications.schedule(reminder);
    }
  }

  Future<void> reconcileAll(
    List<Product> products, {
    required ReminderCopyBuilder copyBuilder,
    CalendarDate? today,
    DateTime Function()? clock,
  }) async {
    final status = await permissionStatus();
    if (status != ReminderPermissionStatus.granted) {
      await _notifications.cancelAll();
      return;
    }

    final planned = ReminderPlanner.plan(
      products: products,
      today: today ?? CalendarDate.today(),
      copyBuilder: copyBuilder,
      clock: clock,
      hour: hour,
      minute: minute,
    );
    await _notifications.replaceAll(planned);
  }
}
