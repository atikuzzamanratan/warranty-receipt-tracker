import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/warranty_status.dart';
import 'product_l10n.dart';

class WarrantyStatusChip extends StatelessWidget {
  const WarrantyStatusChip({required this.status, super.key});

  final WarrantyStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      WarrantyStatus.active => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
      ),
      WarrantyStatus.expiringSoon => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      WarrantyStatus.expired => (
        scheme.errorContainer,
        scheme.onErrorContainer,
      ),
      WarrantyStatus.noWarranty || WarrantyStatus.unknown => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };

    return Semantics(
      label: warrantyStatusLabel(l10n, status),
      child: Chip(
        avatar: Icon(warrantyStatusIcon(status), size: 18, color: fg),
        label: Text(warrantyStatusLabel(l10n, status)),
        backgroundColor: bg,
        labelStyle: TextStyle(color: fg, fontWeight: FontWeight.w600),
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
