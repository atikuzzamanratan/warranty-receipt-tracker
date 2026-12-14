import 'calendar_date.dart';
import 'warranty_duration_unit.dart';
import 'warranty_mode.dart';

/// Domain input for warranty calculation and validation (no persistence fields).
class WarrantyInput {
  const WarrantyInput({
    required this.productName,
    required this.purchaseDate,
    required this.mode,
    this.durationValue,
    this.durationUnit,
    this.manualExpiryDate,
  });

  final String productName;
  final CalendarDate purchaseDate;
  final WarrantyMode mode;

  /// Positive count when [mode] is [WarrantyMode.duration].
  final int? durationValue;
  final WarrantyDurationUnit? durationUnit;

  /// Required when [mode] is [WarrantyMode.manualExpiry].
  final CalendarDate? manualExpiryDate;
}
