import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date_math.dart';

void main() {
  group('CalendarDateMath.addMonths', () {
    test('adds whole calendar months', () {
      expect(
        CalendarDateMath.addMonths(CalendarDate(2024, 1, 15), 1),
        CalendarDate(2024, 2, 15),
      );
      expect(
        CalendarDateMath.addMonths(CalendarDate(2024, 1, 15), 12),
        CalendarDate(2025, 1, 15),
      );
    });

    test('clamps month-end dates to last day of target month', () {
      expect(
        CalendarDateMath.addMonths(CalendarDate(2023, 1, 31), 1),
        CalendarDate(2023, 2, 28),
      );
      expect(
        CalendarDateMath.addMonths(CalendarDate(2024, 1, 31), 1),
        CalendarDate(2024, 2, 29),
      );
      expect(
        CalendarDateMath.addMonths(CalendarDate(2024, 1, 31), 2),
        CalendarDate(2024, 3, 31),
      );
      expect(
        CalendarDateMath.addMonths(CalendarDate(2024, 3, 31), 1),
        CalendarDate(2024, 4, 30),
      );
    });

    test('leap day plus one year clamps to Feb 28', () {
      expect(
        CalendarDateMath.addYears(CalendarDate(2024, 2, 29), 1),
        CalendarDate(2025, 2, 28),
      );
    });

    test('zero months returns same date', () {
      final date = CalendarDate(2024, 5, 10);
      expect(CalendarDateMath.addMonths(date, 0), date);
    });
  });
}
