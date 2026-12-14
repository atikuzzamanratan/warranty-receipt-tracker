import 'warranty_input.dart';
import 'warranty_mode.dart';

/// Validation errors for product / warranty fields (domain-level, localization-agnostic keys).
enum WarrantyValidationError {
  productNameBlank,
  purchaseDateInvalid,
  durationMissingOrInvalid,
  durationUnitMissing,
  manualExpiryMissingOrInvalid,
}

class WarrantyValidationResult {
  const WarrantyValidationResult(this.errors);

  final List<WarrantyValidationError> errors;

  bool get isValid => errors.isEmpty;
}

/// Validates [WarrantyInput] without UI or plugin dependencies.
abstract final class WarrantyValidator {
  static WarrantyValidationResult validate(WarrantyInput input) {
    final errors = <WarrantyValidationError>[];

    if (input.productName.trim().isEmpty) {
      errors.add(WarrantyValidationError.productNameBlank);
    }

    if (!input.purchaseDate.isValid) {
      errors.add(WarrantyValidationError.purchaseDateInvalid);
    }

    // Future purchase dates are allowed (pre-order baseline).

    switch (input.mode) {
      case WarrantyMode.duration:
        final value = input.durationValue;
        if (value == null || value <= 0) {
          errors.add(WarrantyValidationError.durationMissingOrInvalid);
        }
        if (input.durationUnit == null) {
          errors.add(WarrantyValidationError.durationUnitMissing);
        }
      case WarrantyMode.manualExpiry:
        final expiry = input.manualExpiryDate;
        if (expiry == null || !expiry.isValid) {
          errors.add(WarrantyValidationError.manualExpiryMissingOrInvalid);
        }
      case WarrantyMode.none:
      case WarrantyMode.unknown:
        break;
    }

    return WarrantyValidationResult(List.unmodifiable(errors));
  }
}
