import 'package:flutter/material.dart';

import '../../../core/database/built_in_categories.dart';
import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/warranty_duration_unit.dart';
import '../../warranties/domain/warranty_mode.dart';
import '../../warranties/domain/warranty_status.dart';
import '../../warranties/domain/warranty_validator.dart';
import '../domain/attachment_kind.dart';

String categoryLabel(AppLocalizations l10n, String categoryId) {
  return switch (categoryId) {
    BuiltInCategoryIds.mobilePhones => l10n.categoryMobilePhones,
    BuiltInCategoryIds.computersLaptops => l10n.categoryComputersLaptops,
    BuiltInCategoryIds.tvsEntertainment => l10n.categoryTvsEntertainment,
    BuiltInCategoryIds.homeAppliances => l10n.categoryHomeAppliances,
    BuiltInCategoryIds.kitchenAppliances => l10n.categoryKitchenAppliances,
    BuiltInCategoryIds.furniture => l10n.categoryFurniture,
    BuiltInCategoryIds.vehiclesAccessories => l10n.categoryVehiclesAccessories,
    BuiltInCategoryIds.toolsEquipment => l10n.categoryToolsEquipment,
    BuiltInCategoryIds.fashionAccessories => l10n.categoryFashionAccessories,
    BuiltInCategoryIds.other => l10n.categoryOther,
    _ => categoryId,
  };
}

String warrantyStatusLabel(AppLocalizations l10n, WarrantyStatus status) {
  return switch (status) {
    WarrantyStatus.active => l10n.statusActive,
    WarrantyStatus.expiringSoon => l10n.statusExpiringSoon,
    WarrantyStatus.expired => l10n.statusExpired,
    WarrantyStatus.noWarranty => l10n.statusNoWarranty,
    WarrantyStatus.unknown => l10n.statusUnknown,
  };
}

String warrantyModeLabel(AppLocalizations l10n, WarrantyMode mode) {
  return switch (mode) {
    WarrantyMode.duration => l10n.warrantyModeDuration,
    WarrantyMode.manualExpiry => l10n.warrantyModeManual,
    WarrantyMode.none => l10n.warrantyModeNone,
    WarrantyMode.unknown => l10n.warrantyModeUnknown,
  };
}

String durationUnitLabel(AppLocalizations l10n, WarrantyDurationUnit unit) {
  return switch (unit) {
    WarrantyDurationUnit.months => l10n.durationUnitMonths,
    WarrantyDurationUnit.years => l10n.durationUnitYears,
  };
}

String validationErrorLabel(
  AppLocalizations l10n,
  WarrantyValidationError error,
) {
  return switch (error) {
    WarrantyValidationError.productNameBlank => l10n.validationNameBlank,
    WarrantyValidationError.purchaseDateInvalid =>
      l10n.validationPurchaseDateInvalid,
    WarrantyValidationError.durationMissingOrInvalid =>
      l10n.validationDurationInvalid,
    WarrantyValidationError.durationUnitMissing =>
      l10n.validationDurationUnitMissing,
    WarrantyValidationError.manualExpiryMissingOrInvalid =>
      l10n.validationManualExpiryInvalid,
  };
}

IconData warrantyStatusIcon(WarrantyStatus status) {
  return switch (status) {
    WarrantyStatus.active => Icons.verified_outlined,
    WarrantyStatus.expiringSoon => Icons.schedule,
    WarrantyStatus.expired => Icons.event_busy,
    WarrantyStatus.noWarranty => Icons.block,
    WarrantyStatus.unknown => Icons.help_outline,
  };
}

String attachmentKindLabel(AppLocalizations l10n, AttachmentKind kind) {
  return switch (kind) {
    AttachmentKind.receipt => l10n.attachmentKindReceipt,
    AttachmentKind.warrantyCard => l10n.attachmentKindWarrantyCard,
    AttachmentKind.productPhoto => l10n.attachmentKindProductPhoto,
    AttachmentKind.other => l10n.attachmentKindOther,
  };
}
