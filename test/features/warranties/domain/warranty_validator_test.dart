import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_keeper/features/warranties/domain/calendar_date.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_duration_unit.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_input.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_mode.dart';
import 'package:warranty_keeper/features/warranties/domain/warranty_validator.dart';

void main() {
  group('WarrantyValidator', () {
    test('requires non-blank product name', () {
      final result = WarrantyValidator.validate(
        WarrantyInput(
          productName: '   ',
          purchaseDate: CalendarDate(2024, 1, 1),
          mode: WarrantyMode.none,
        ),
      );
      expect(result.isValid, isFalse);
      expect(result.errors, contains(WarrantyValidationError.productNameBlank));
    });

    test('duration mode requires positive value and unit', () {
      final result = WarrantyValidator.validate(
        const WarrantyInput(
          productName: 'Phone',
          purchaseDate: CalendarDate(2024, 1, 1),
          mode: WarrantyMode.duration,
          durationValue: 0,
        ),
      );
      expect(
        result.errors,
        containsAll([
          WarrantyValidationError.durationMissingOrInvalid,
          WarrantyValidationError.durationUnitMissing,
        ]),
      );
    });

    test('manual expiry mode requires valid expiry date', () {
      final result = WarrantyValidator.validate(
        const WarrantyInput(
          productName: 'Phone',
          purchaseDate: CalendarDate(2024, 1, 1),
          mode: WarrantyMode.manualExpiry,
        ),
      );
      expect(
        result.errors,
        contains(WarrantyValidationError.manualExpiryMissingOrInvalid),
      );
    });

    test('valid duration input passes', () {
      final result = WarrantyValidator.validate(
        const WarrantyInput(
          productName: 'Phone',
          purchaseDate: CalendarDate(2024, 1, 1),
          mode: WarrantyMode.duration,
          durationValue: 12,
          durationUnit: WarrantyDurationUnit.months,
        ),
      );
      expect(result.isValid, isTrue);
    });

    test('allows future purchase dates (pre-order baseline)', () {
      final result = WarrantyValidator.validate(
        WarrantyInput(
          productName: 'Pre-order phone',
          purchaseDate: CalendarDate(2099, 1, 1),
          mode: WarrantyMode.none,
        ),
      );
      expect(result.isValid, isTrue);
    });
  });
}
