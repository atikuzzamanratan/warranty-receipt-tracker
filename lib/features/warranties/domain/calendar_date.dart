/// A timezone-free calendar date (year-month-day only).
///
/// Purchase and warranty expiry values must use this type (or ISO `YYYY-MM-DD`)
/// so local midnight / UTC conversions cannot shift the day.
class CalendarDate implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day)
    : assert(year >= 1),
      assert(month >= 1 && month <= 12),
      assert(day >= 1 && day <= 31);

  final int year;
  final int month;
  final int day;

  /// Creates a [CalendarDate] from local calendar components of [dateTime].
  factory CalendarDate.fromDateTime(DateTime dateTime) {
    return CalendarDate(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Parses ISO-8601 calendar dates (`YYYY-MM-DD`).
  factory CalendarDate.parseIso(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) {
      throw FormatException('Invalid calendar date: $value');
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (year < 1 ||
        month < 1 ||
        month > 12 ||
        day < 1 ||
        day > daysInMonth(year, month)) {
      throw FormatException('Invalid calendar date: $value');
    }
    return CalendarDate(year, month, day);
  }

  /// Today in the device's local calendar.
  factory CalendarDate.today([DateTime Function()? clock]) {
    final now = clock?.call() ?? DateTime.now();
    return CalendarDate.fromDateTime(now);
  }

  /// Whether [year]/[month]/[day] exists on the Gregorian calendar.
  bool get isValid {
    if (month < 1 || month > 12 || day < 1) return false;
    return day <= daysInMonth(year, month);
  }

  static int daysInMonth(int year, int month) {
    const lengths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (month == 2 && isLeapYear(year)) return 29;
    return lengths[month - 1];
  }

  static bool isLeapYear(int year) {
    if (year % 400 == 0) return true;
    if (year % 100 == 0) return false;
    return year % 4 == 0;
  }

  /// Last calendar day of this date's month.
  CalendarDate get lastDayOfMonth =>
      CalendarDate(year, month, daysInMonth(year, month));

  String toIso8601String() {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$year-$m-$d';
  }

  /// Midday local [DateTime] used only for day-difference math; never for storage.
  DateTime toDateTimeLocal() => DateTime(year, month, day, 12);

  int differenceInDays(CalendarDate other) {
    return toDateTimeLocal().difference(other.toDateTimeLocal()).inDays;
  }

  CalendarDate addDays(int days) {
    final result = toDateTimeLocal().add(Duration(days: days));
    return CalendarDate.fromDateTime(result);
  }

  @override
  int compareTo(CalendarDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool isBefore(CalendarDate other) => compareTo(other) < 0;
  bool isAfter(CalendarDate other) => compareTo(other) > 0;
  bool isBeforeOrEqual(CalendarDate other) => compareTo(other) <= 0;
  bool isAfterOrEqual(CalendarDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) {
    return other is CalendarDate &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIso8601String();
}
