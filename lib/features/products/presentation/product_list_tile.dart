import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';
import '../domain/product.dart';
import 'category_icons.dart';
import 'product_l10n.dart';
import 'warranty_status_chip.dart';

class ProductListTile extends StatelessWidget {
  const ProductListTile({
    required this.product,
    required this.onTap,
    this.index,
    this.today,
    this.expiringSoonDays = WarrantyCalculator.defaultExpiringSoonDays,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;

  /// 1-based position shown on My stuff when provided.
  final int? index;
  final CalendarDate? today;
  final int expiringSoonDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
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
    final metaLine = [
      categoryLabel(l10n, product.categoryId),
      if (product.brand != null && product.brand!.trim().isNotEmpty)
        product.brand!.trim(),
    ].join(' · ');

    final expiry = product.warrantyExpiryDate;
    final String? expiryLine;
    final String? daysLine;
    final Color? daysColor;
    if (expiry != null) {
      expiryLine = l10n.expiresOn(dateFormat.format(expiry.toDateTimeLocal()));
      final days = expiry.differenceInDays(effectiveToday);
      if (status == WarrantyStatus.expired || days < 0) {
        daysLine = warrantyStatusLabel(l10n, WarrantyStatus.expired);
        daysColor = _daysLeftColor(context, days: days, status: status);
      } else if (status == WarrantyStatus.active ||
          status == WarrantyStatus.expiringSoon) {
        daysLine = l10n.daysRemaining(days);
        daysColor = _daysLeftColor(context, days: days, status: status);
      } else {
        daysLine = null;
        daysColor = null;
      }
    } else {
      expiryLine = null;
      daysLine = null;
      daysColor = null;
    }

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: SizedBox(
        width: index != null ? 76 : 44,
        child: Row(
          children: [
            if (index != null) ...[
              SizedBox(
                width: 28,
                child: Text(
                  '$index',
                  textAlign: TextAlign.center,
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            CategoryIconBadge(categoryId: product.categoryId),
          ],
        ),
      ),
      title: Text(
        product.name,
        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(
            metaLine,
            style: textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (expiryLine != null) ...[
            const SizedBox(height: 2),
            Text(
              expiryLine,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (daysLine != null && daysColor != null) ...[
            const SizedBox(height: 2),
            Text(
              daysLine,
              style: textTheme.labelLarge?.copyWith(
                color: daysColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
      trailing: WarrantyStatusChip(status: status),
    );
  }
}

/// Alert colors for remaining coverage: green → amber → orange → red.
Color _daysLeftColor(
  BuildContext context, {
  required int days,
  required WarrantyStatus status,
}) {
  final brightness = Theme.of(context).brightness;
  final isDark = brightness == Brightness.dark;

  if (status == WarrantyStatus.expired || days < 0) {
    return isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828);
  }
  if (days <= 7) {
    return isDark ? const Color(0xFFFFAB40) : const Color(0xFFE65100);
  }
  if (days <= 30) {
    return isDark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825);
  }
  return isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32);
}
