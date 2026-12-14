import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';
import '../domain/product.dart';
import 'product_l10n.dart';
import 'warranty_status_chip.dart';

class ProductListTile extends StatelessWidget {
  const ProductListTile({
    required this.product,
    required this.onTap,
    this.today,
    this.expiringSoonDays = WarrantyCalculator.defaultExpiringSoonDays,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final CalendarDate? today;
  final int expiringSoonDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effectiveToday = today ?? CalendarDate.today();
    final status = WarrantyCalculator.determineStatus(
      mode: product.warrantyMode,
      expiryDate: product.warrantyExpiryDate,
      today: effectiveToday,
      expiringSoonDays: expiringSoonDays,
    );
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    final subtitleParts = <String>[
      categoryLabel(l10n, product.categoryId),
      if (product.brand != null && product.brand!.trim().isNotEmpty)
        product.brand!.trim(),
    ];

    String? expiryLine;
    final expiry = product.warrantyExpiryDate;
    if (expiry != null) {
      expiryLine = l10n.expiresOn(dateFormat.format(expiry.toDateTimeLocal()));
      if (status == WarrantyStatus.active ||
          status == WarrantyStatus.expiringSoon) {
        final days = expiry.differenceInDays(effectiveToday);
        expiryLine = '$expiryLine · ${l10n.daysRemaining(days)}';
      }
    }

    return ListTile(
      onTap: onTap,
      isThreeLine: expiryLine != null,
      title: Text(product.name),
      subtitle: Text([subtitleParts.join(' · '), ?expiryLine].join('\n')),
      trailing: WarrantyStatusChip(status: status),
    );
  }
}
