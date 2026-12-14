import '../../features/products/domain/product.dart';
import '../../features/warranties/domain/calendar_date.dart';
import '../../features/warranties/domain/reminder_schedule.dart';
import '../../features/warranties/domain/warranty_mode.dart';
import 'reminder_ids.dart';
import 'reminder_notification_port.dart';

typedef ReminderCopyBuilder = ({String title, String body}) Function({
  required String productName,
  required int daysBeforeExpiry,
});

/// Pure planning of which OS notifications should exist for products.
abstract final class ReminderPlanner {
  /// Default local clock time for reminders (temporary baseline: 09:00).
  static const int defaultHour = 9;
  static const int defaultMinute = 0;

  static List<ScheduledReminder> plan({
    required List<Product> products,
    required CalendarDate today,
    required ReminderCopyBuilder copyBuilder,
    DateTime Function()? clock,
    int hour = defaultHour,
    int minute = defaultMinute,
  }) {
    final now = clock?.call() ?? DateTime.now();
    final planned = <ScheduledReminder>[];

    for (final product in products) {
      if (!product.reminderEnabled) continue;
      if (product.warrantyMode == WarrantyMode.none ||
          product.warrantyMode == WarrantyMode.unknown) {
        continue;
      }
      final expiry = product.warrantyExpiryDate;
      if (expiry == null) continue;

      final offsets = product.reminderOffsetsDays.isEmpty
          ? ReminderSchedule.defaultOffsetsDays
          : product.reminderOffsetsDays;

      final dates = ReminderSchedule.reminderDates(
        expiryDate: expiry,
        today: today,
        offsetsDays: offsets,
      );

      for (final offset in offsets) {
        final fireDate = expiry.addDays(-offset);
        if (!dates.contains(fireDate)) continue;

        final fireAt = DateTime(
          fireDate.year,
          fireDate.month,
          fireDate.day,
          hour,
          minute,
        );
        if (!fireAt.isAfter(now)) continue;

        final copy = copyBuilder(
          productName: product.name,
          daysBeforeExpiry: offset,
        );

        planned.add(
          ScheduledReminder(
            id: ReminderIds.forProductOffset(product.id, offset),
            productId: product.id,
            productName: product.name,
            categoryId: product.categoryId,
            fireAt: fireAt,
            daysBeforeExpiry: offset,
            title: copy.title,
            body: copy.body,
          ),
        );
      }
    }

    planned.sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return planned;
  }
}
