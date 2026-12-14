import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_calculator.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_duration_unit.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_input.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_status.dart';

void main() {
  group('WarrantyCalculator.calculateExpiry', () {
    test('duration months from purchase date', () {
      final input = WarrantyInput(
        productName: 'Phone',
        purchaseDate: CalendarDate(2024, 1, 15),
        mode: WarrantyMode.duration,
        durationValue: 12,
        durationUnit: WarrantyDurationUnit.months,
      );
      expect(
        WarrantyCalculator.calculateExpiry(input),
        CalendarDate(2025, 1, 15),
      );
    });

    test('duration years with month-end clamp', () {
      final input = WarrantyInput(
        productName: 'TV',
        purchaseDate: CalendarDate(2024, 2, 29),
        mode: WarrantyMode.duration,
        durationValue: 1,
        durationUnit: WarrantyDurationUnit.years,
      );
      expect(
        WarrantyCalculator.calculateExpiry(input),
        CalendarDate(2025, 2, 28),
      );
    });

    test('manual expiry returns provided date', () {
      final expiry = CalendarDate(2026, 6, 1);
      final input = WarrantyInput(
        productName: 'Laptop',
        purchaseDate: CalendarDate(2024, 6, 1),
        mode: WarrantyMode.manualExpiry,
        manualExpiryDate: expiry,
      );
      expect(WarrantyCalculator.calculateExpiry(input), expiry);
    });

    test('none and unknown have no expiry', () {
      expect(
        WarrantyCalculator.calculateExpiry(
          WarrantyInput(
            productName: 'Cable',
            purchaseDate: CalendarDate(2024, 1, 1),
            mode: WarrantyMode.none,
          ),
        ),
        isNull,
      );
      expect(
        WarrantyCalculator.calculateExpiry(
          WarrantyInput(
            productName: 'Gift',
            purchaseDate: CalendarDate(2024, 1, 1),
            mode: WarrantyMode.unknown,
          ),
        ),
        isNull,
      );
    });
  });

  group('WarrantyCalculator.determineStatus inclusivity', () {
    final expiry = CalendarDate(2024, 6, 15);

    test('day before expiry within threshold is expiringSoon', () {
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.duration,
          expiryDate: expiry,
          today: CalendarDate(2024, 6, 14),
        ),
        WarrantyStatus.expiringSoon,
      );
    });

    test(
      'expiry day itself is still covered (expiringSoon when within window)',
      () {
        expect(
          WarrantyCalculator.determineStatus(
            mode: WarrantyMode.manualExpiry,
            expiryDate: expiry,
            today: expiry,
          ),
          WarrantyStatus.expiringSoon,
        );
      },
    );

    test('day after expiry is expired', () {
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.duration,
          expiryDate: expiry,
          today: CalendarDate(2024, 6, 16),
        ),
        WarrantyStatus.expired,
      );
    });

    test('well before threshold is active', () {
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.duration,
          expiryDate: expiry,
          today: CalendarDate(2024, 1, 1),
          expiringSoonDays: 30,
        ),
        WarrantyStatus.active,
      );
    });

    test('exactly 30 days before is expiringSoon', () {
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.duration,
          expiryDate: CalendarDate(2024, 7, 1),
          today: CalendarDate(2024, 6, 1),
          expiringSoonDays: 30,
        ),
        WarrantyStatus.expiringSoon,
      );
    });

    test('none and unknown statuses', () {
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.none,
          expiryDate: null,
          today: CalendarDate(2024, 1, 1),
        ),
        WarrantyStatus.noWarranty,
      );
      expect(
        WarrantyCalculator.determineStatus(
          mode: WarrantyMode.unknown,
          expiryDate: null,
          today: CalendarDate(2024, 1, 1),
        ),
        WarrantyStatus.unknown,
      );
    });
  });

  group('WarrantyCalculator.evaluate', () {
    test('returns days remaining including today on expiry day', () {
      final result = WarrantyCalculator.evaluate(
        WarrantyInput(
          productName: 'Fan',
          purchaseDate: CalendarDate(2023, 6, 15),
          mode: WarrantyMode.manualExpiry,
          manualExpiryDate: CalendarDate(2024, 6, 15),
        ),
        today: CalendarDate(2024, 6, 15),
      );
      expect(result.status, WarrantyStatus.expiringSoon);
      expect(result.daysRemaining, 0);
      expect(result.expiryDate, CalendarDate(2024, 6, 15));
    });
  });
}
