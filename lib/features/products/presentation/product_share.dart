import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';
import '../domain/product.dart';
import 'product_l10n.dart';

/// Opens the system share sheet with a plain-text product summary.
Future<void> shareProduct({
  required Product product,
  required AppLocalizations l10n,
  required String localeName,
  int expiringSoonDays = WarrantyCalculator.defaultExpiringSoonDays,
}) {
  final text = buildProductShareText(
    product: product,
    l10n: l10n,
    localeName: localeName,
    expiringSoonDays: expiringSoonDays,
  );
  return SharePlus.instance.share(
    ShareParams(text: text, subject: product.name),
  );
}

String buildProductShareText({
  required Product product,
  required AppLocalizations l10n,
  required String localeName,
  int expiringSoonDays = WarrantyCalculator.defaultExpiringSoonDays,
  CalendarDate? today,
}) {
  final dateFormat = DateFormat.yMMMd(localeName);
  final effectiveToday = today ?? CalendarDate.today();
  final lines = <String>[
    product.name,
    '${l10n.fieldCategory}: ${categoryLabel(l10n, product.categoryId)}',
  ];

  void addField(String label, String? value) {
    final trimmed = value?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      lines.add('$label: $trimmed');
    }
  }

  addField(l10n.fieldBrand, product.brand);
  addField(l10n.fieldModel, product.model);
  addField(l10n.fieldSerialNumber, product.serialNumber);

  lines.add(
    l10n.purchasedOn(dateFormat.format(product.purchaseDate.toDateTimeLocal())),
  );

  addField(l10n.fieldSellerName, product.sellerName);
  addField(l10n.fieldSellerPhone, product.sellerPhone);

  lines.add(
    '${l10n.fieldWarrantyMode}: ${warrantyModeLabel(l10n, product.warrantyMode)}',
  );

  final expiry = product.warrantyExpiryDate;
  if (expiry != null) {
    lines.add(l10n.expiresOn(dateFormat.format(expiry.toDateTimeLocal())));
  }

  final status = WarrantyCalculator.determineStatus(
    mode: product.warrantyMode,
    expiryDate: product.warrantyExpiryDate,
    today: effectiveToday,
    expiringSoonDays: expiringSoonDays,
  );
  lines.add(warrantyStatusLabel(l10n, status));

  if (expiry != null &&
      (status == WarrantyStatus.active ||
          status == WarrantyStatus.expiringSoon)) {
    lines.add(l10n.daysRemaining(expiry.differenceInDays(effectiveToday)));
  }

  addField(l10n.fieldNotes, product.notes);

  lines
    ..add('')
    ..add(l10n.shareProductFooter);

  return lines.join('\n');
}
