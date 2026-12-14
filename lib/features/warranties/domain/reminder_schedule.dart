import 'calendar_date.dart';

/// Computes local reminder fire dates from an expiry date and day-offsets.
///
/// Does not schedule OS notifications — that belongs to the reminders feature.
abstract final class ReminderSchedule {
  /// Default offsets from product docs: 30, 7, and 1 day before expiry.
  static const List<int> defaultOffsetsDays = [30, 7, 1];

  /// Returns reminder calendar dates that are strictly after [today]
  /// (or on/after [today] when [includeToday] is true) and on/before expiry.
  ///
  /// Past offsets relative to [today] are omitted. Duplicates are removed.
  /// Results are sorted ascending.
  static List<CalendarDate> reminderDates({
    required CalendarDate expiryDate,
    required CalendarDate today,
    List<int> offsetsDays = defaultOffsetsDays,
    bool includeToday = true,
  }) {
    if (!expiryDate.isValid || !today.isValid) {
      throw ArgumentError('expiryDate and today must be valid calendar dates');
    }

    final unique = <CalendarDate>{};
    for (final offset in offsetsDays) {
      if (offset < 0) {
        throw ArgumentError.value(offset, 'offsetsDays', 'Must be >= 0');
      }
      final fireDate = expiryDate.addDays(-offset);
      final isFutureOrToday = includeToday
          ? fireDate.isAfterOrEqual(today)
          : fireDate.isAfter(today);
      // Only schedule on/before expiry; never after coverage ends.
      if (isFutureOrToday && fireDate.isBeforeOrEqual(expiryDate)) {
        unique.add(fireDate);
      }
    }

    final sorted = unique.toList()..sort();
    return sorted;
  }
}
