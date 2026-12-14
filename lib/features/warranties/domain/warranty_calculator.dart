import 'calendar_date.dart';
import 'calendar_date_math.dart';
import 'warranty_duration_unit.dart';
import 'warranty_input.dart';
import 'warranty_mode.dart';
import 'warranty_status.dart';

/// Pure warranty date and status rules (no Flutter / plugin dependencies).
///
/// Expiry inclusivity baseline: the expiry calendar day is still [WarrantyStatus.active]
/// (or [WarrantyStatus.expiringSoon] if within the threshold). [WarrantyStatus.expired]
/// starts the following calendar day.
abstract final class WarrantyCalculator {
  static const int defaultExpiringSoonDays = 30;

  /// Returns the effective expiry date, or `null` when mode has no expiry.
  static CalendarDate? calculateExpiry(WarrantyInput input) {
    switch (input.mode) {
      case WarrantyMode.none:
      case WarrantyMode.unknown:
        return null;
      case WarrantyMode.manualExpiry:
        final expiry = input.manualExpiryDate;
        if (expiry == null || !expiry.isValid) {
          throw ArgumentError(
            'manualExpiryDate is required for manualExpiry mode',
          );
        }
        return expiry;
      case WarrantyMode.duration:
        final value = input.durationValue;
        final unit = input.durationUnit;
        if (value == null || value <= 0 || unit == null) {
          throw ArgumentError(
            'Positive durationValue and durationUnit are required for duration mode',
          );
        }
        if (!input.purchaseDate.isValid) {
          throw ArgumentError('purchaseDate must be a valid calendar date');
        }
        return switch (unit) {
          WarrantyDurationUnit.months => CalendarDateMath.addMonths(
            input.purchaseDate,
            value,
          ),
          WarrantyDurationUnit.years => CalendarDateMath.addYears(
            input.purchaseDate,
            value,
          ),
        };
    }
  }

  /// Derives status from [mode], optional [expiryDate], and [today].
  static WarrantyStatus determineStatus({
    required WarrantyMode mode,
    required CalendarDate? expiryDate,
    required CalendarDate today,
    int expiringSoonDays = defaultExpiringSoonDays,
  }) {
    if (expiringSoonDays < 0) {
      throw ArgumentError.value(expiringSoonDays, 'expiringSoonDays');
    }

    switch (mode) {
      case WarrantyMode.none:
        return WarrantyStatus.noWarranty;
      case WarrantyMode.unknown:
        return WarrantyStatus.unknown;
      case WarrantyMode.duration:
      case WarrantyMode.manualExpiry:
        if (expiryDate == null || !expiryDate.isValid) {
          return WarrantyStatus.unknown;
        }
        // Inclusive expiry: still covered on the expiry day.
        if (today.isAfter(expiryDate)) {
          return WarrantyStatus.expired;
        }
        final daysRemaining = expiryDate.differenceInDays(today);
        if (daysRemaining <= expiringSoonDays) {
          return WarrantyStatus.expiringSoon;
        }
        return WarrantyStatus.active;
    }
  }

  /// Convenience: calculate expiry then status for an input.
  static WarrantyEvaluation evaluate(
    WarrantyInput input, {
    required CalendarDate today,
    int expiringSoonDays = defaultExpiringSoonDays,
  }) {
    final expiry = switch (input.mode) {
      WarrantyMode.none || WarrantyMode.unknown => null,
      WarrantyMode.duration ||
      WarrantyMode.manualExpiry => calculateExpiry(input),
    };

    final status = determineStatus(
      mode: input.mode,
      expiryDate: expiry,
      today: today,
      expiringSoonDays: expiringSoonDays,
    );

    final daysRemaining = expiry == null || today.isAfter(expiry)
        ? null
        : expiry.differenceInDays(today);

    return WarrantyEvaluation(
      expiryDate: expiry,
      status: status,
      daysRemaining: daysRemaining,
    );
  }
}

class WarrantyEvaluation {
  const WarrantyEvaluation({
    required this.expiryDate,
    required this.status,
    required this.daysRemaining,
  });

  final CalendarDate? expiryDate;
  final WarrantyStatus status;

  /// Whole days from today through expiry inclusive of today; `null` if N/A or expired.
  final int? daysRemaining;
}
