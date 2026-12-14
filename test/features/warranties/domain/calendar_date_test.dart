import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';

void main() {
  group('CalendarDate', () {
    test('parses and formats ISO dates', () {
      final date = CalendarDate.parseIso('2024-02-29');
      expect(date.year, 2024);
      expect(date.month, 2);
      expect(date.day, 29);
      expect(date.toIso8601String(), '2024-02-29');
    });

    test('rejects invalid ISO dates', () {
      expect(() => CalendarDate.parseIso('2023-02-29'), throwsFormatException);
      expect(() => CalendarDate.parseIso('2024-13-01'), throwsFormatException);
      expect(() => CalendarDate.parseIso('not-a-date'), throwsFormatException);
    });

    test('leap year detection', () {
      expect(CalendarDate.isLeapYear(2024), isTrue);
      expect(CalendarDate.isLeapYear(2000), isTrue);
      expect(CalendarDate.isLeapYear(1900), isFalse);
      expect(CalendarDate.isLeapYear(2023), isFalse);
    });

    test('differenceInDays is stable across DST-safe midday conversion', () {
      final a = CalendarDate(2024, 3, 9);
      final b = CalendarDate(2024, 3, 11);
      expect(b.differenceInDays(a), 2);
      expect(a.differenceInDays(b), -2);
    });

    test('addDays crosses month and year boundaries', () {
      expect(CalendarDate(2023, 12, 31).addDays(1), CalendarDate(2024, 1, 1));
      expect(CalendarDate(2024, 2, 28).addDays(1), CalendarDate(2024, 2, 29));
    });
  });
}
