import 'reminder_permission_status.dart';

class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.productId,
    required this.productName,
    required this.categoryId,
    required this.fireAt,
    required this.daysBeforeExpiry,
    required this.title,
    required this.body,
  });

  final int id;
  final String productId;
  final String productName;
  final String categoryId;
  final DateTime fireAt;
  final int daysBeforeExpiry;
  final String title;
  final String body;
}

/// Platform boundary for local warranty reminders.
abstract class ReminderNotificationPort {
  Future<void> initialize();

  Future<ReminderPermissionStatus> permissionStatus();

  /// Callers must educate the user first, then request OS permission.
  Future<ReminderPermissionStatus> requestPermission();

  Future<void> cancelIds(Iterable<int> ids);

  Future<void> cancelAll();

  Future<void> schedule(ScheduledReminder reminder);

  /// Cancel everything, then schedule [reminders].
  Future<void> replaceAll(List<ScheduledReminder> reminders);
}
