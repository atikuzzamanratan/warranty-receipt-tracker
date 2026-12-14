import 'calendar_date.dart';

/// Calendar arithmetic for warranty durations.
///
/// Rules (Phase 2 temporary baseline — see DECISIONS_AND_OPEN_QUESTIONS.md):
/// - Add whole calendar months/years (not 30-day / 365-day approximations).
/// - If the source day-of-month does not exist in the target month, clamp to
///   that month's last day (e.g. 31 Jan + 1 month → 28/29 Feb).
abstract final class CalendarDateMath {
  /// Adds [months] to [date] using calendar months with end-of-month clamping.
  static CalendarDate addMonths(CalendarDate date, int months) {
    if (!date.isValid) {
      throw ArgumentError.value(date, 'date', 'Invalid calendar date');
    }

    final totalMonths = (date.year * 12 + (date.month - 1)) + months;
    var year = totalMonths ~/ 12;
    var month = (totalMonths % 12) + 1;
    if (month < 1) {
      // Defensive: Dart ~/ truncates toward zero; normalize negative totals.
      year -= 1;
      month += 12;
    }

    final day = date.day.clamp(1, CalendarDate.daysInMonth(year, month));
    return CalendarDate(year, month, day);
  }

  /// Adds [years] using the same clamping rule (via months).
  static CalendarDate addYears(CalendarDate date, int years) {
    return addMonths(date, years * 12);
  }
}
