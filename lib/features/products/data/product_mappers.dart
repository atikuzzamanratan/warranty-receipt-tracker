import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_duration_unit.dart';
import '../../warranties/domain/warranty_input.dart';
import '../../warranties/domain/warranty_mode.dart';
import '../domain/attachment.dart';
import '../domain/attachment_kind.dart';
import '../domain/category.dart';
import '../domain/product.dart';

ProductCategory mapCategoryRow(CategoryRow row) {
  return ProductCategory(
    id: row.id,
    nameKey: row.nameKey,
    isBuiltIn: row.isBuiltIn,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt,
  );
}

Attachment mapAttachmentRow(AttachmentRow row) {
  return Attachment(
    id: row.id,
    productId: row.productId,
    kind: AttachmentKind.values.byName(row.kind),
    relativePath: row.relativePath,
    mimeType: row.mimeType,
    fileSizeBytes: row.fileSizeBytes,
    displayName: row.displayName,
    createdAt: row.createdAt,
  );
}

List<int> decodeReminderOffsets(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! List) return const [30, 7, 1];
  return decoded.map((e) => (e as num).toInt()).toList(growable: false);
}

String encodeReminderOffsets(List<int> offsets) => jsonEncode(offsets);

/// Resolves the stored/display expiry using duration source-of-truth when needed.
CalendarDate? resolveExpiryDate({
  required WarrantyMode mode,
  required CalendarDate purchaseDate,
  required int? durationValue,
  required WarrantyDurationUnit? durationUnit,
  required String? storedExpiryIso,
}) {
  switch (mode) {
    case WarrantyMode.none:
    case WarrantyMode.unknown:
      return null;
    case WarrantyMode.manualExpiry:
      if (storedExpiryIso == null) return null;
      return CalendarDate.parseIso(storedExpiryIso);
    case WarrantyMode.duration:
      return WarrantyCalculator.calculateExpiry(
        WarrantyInput(
          productName: '_',
          purchaseDate: purchaseDate,
          mode: WarrantyMode.duration,
          durationValue: durationValue,
          durationUnit: durationUnit,
        ),
      );
  }
}

/// Expiry ISO to persist for indexing (manual as entered; duration recalculated).
String? expiryIsoForStorage({
  required WarrantyMode mode,
  required CalendarDate purchaseDate,
  required int? durationValue,
  required WarrantyDurationUnit? durationUnit,
  required CalendarDate? manualExpiry,
}) {
  switch (mode) {
    case WarrantyMode.none:
    case WarrantyMode.unknown:
      return null;
    case WarrantyMode.manualExpiry:
      return manualExpiry?.toIso8601String();
    case WarrantyMode.duration:
      final expiry = WarrantyCalculator.calculateExpiry(
        WarrantyInput(
          productName: '_',
          purchaseDate: purchaseDate,
          mode: WarrantyMode.duration,
          durationValue: durationValue,
          durationUnit: durationUnit,
        ),
      );
      return expiry!.toIso8601String();
  }
}

Product mapProductRow(
  ProductRow row, {
  List<Attachment> attachments = const [],
}) {
  final mode = WarrantyMode.values.byName(row.warrantyMode);
  final purchaseDate = CalendarDate.parseIso(row.purchaseDate);
  final durationUnit = row.warrantyDurationUnit == null
      ? null
      : WarrantyDurationUnit.values.byName(row.warrantyDurationUnit!);

  return Product(
    id: row.id,
    name: row.name,
    categoryId: row.categoryId,
    brand: row.brand,
    model: row.model,
    serialNumber: row.serialNumber,
    purchaseDate: purchaseDate,
    purchasePriceMinor: row.purchasePriceMinor,
    currencyCode: row.currencyCode,
    sellerName: row.sellerName,
    sellerPhone: row.sellerPhone,
    sellerAddress: row.sellerAddress,
    warrantyMode: mode,
    warrantyDurationValue: row.warrantyDurationValue,
    warrantyDurationUnit: durationUnit,
    warrantyExpiryDate: resolveExpiryDate(
      mode: mode,
      purchaseDate: purchaseDate,
      durationValue: row.warrantyDurationValue,
      durationUnit: durationUnit,
      storedExpiryIso: row.warrantyExpiryDate,
    ),
    warrantyNotes: row.warrantyNotes,
    notes: row.notes,
    reminderEnabled: row.reminderEnabled,
    reminderOffsetsDays: decodeReminderOffsets(row.reminderOffsetsJson),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    archivedAt: row.archivedAt,
    attachments: attachments,
  );
}
