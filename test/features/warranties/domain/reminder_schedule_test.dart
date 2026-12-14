import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/reminder_schedule.dart';

void main() {
  group('ReminderSchedule', () {
    test('generates default 30/7/1 offsets before expiry', () {
      final dates = ReminderSchedule.reminderDates(
        expiryDate: CalendarDate(2024, 6, 30),
        today: CalendarDate(2024, 1, 1),
      );
      expect(dates, [
        CalendarDate(2024, 5, 31), // 30 days before
        CalendarDate(2024, 6, 23), // 7 days before
        CalendarDate(2024, 6, 29), // 1 day before
      ]);
    });

    test('skips offsets that are already in the past', () {
      final dates = ReminderSchedule.reminderDates(
        expiryDate: CalendarDate(2024, 6, 30),
        today: CalendarDate(2024, 6, 25),
      );
      expect(dates, [CalendarDate(2024, 6, 29)]);
    });

    test('includes today when an offset lands on today', () {
      final dates = ReminderSchedule.reminderDates(
        expiryDate: CalendarDate(2024, 6, 30),
        today: CalendarDate(2024, 6, 23),
      );
      expect(dates, contains(CalendarDate(2024, 6, 23)));
    });

    test('handles leap-day adjacent expiry', () {
      final dates = ReminderSchedule.reminderDates(
        expiryDate: CalendarDate(2024, 3, 1),
        today: CalendarDate(2024, 1, 1),
        offsetsDays: const [1],
      );
      expect(dates, [CalendarDate(2024, 2, 29)]);
    });
  });
}
