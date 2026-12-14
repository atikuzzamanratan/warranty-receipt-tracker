import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/monetization/free_tier_limit_exception.dart';
import '../../../l10n/app_localizations.dart';

Future<void> showFreeTierLimitDialog(
  BuildContext context,
  FreeTierLimitException error,
) {
  final l10n = AppLocalizations.of(context);
  final message = switch (error.kind) {
    FreeTierLimitKind.products => l10n.proLimitProducts(error.limit),
    FreeTierLimitKind.attachments => l10n.proLimitAttachments(error.limit),
  };

  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.proUpgradeTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.closeAction),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.settings);
            },
            child: Text(l10n.proGoToSettings),
          ),
        ],
      );
    },
  );
}

Future<void> showBillingMessage(
  BuildContext context, {
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        title: Text(l10n.settingsProTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.closeAction),
          ),
        ],
      );
    },
  );
}

String billingErrorMessage(AppLocalizations l10n, String? code) {
  return switch (code) {
    'billing_unavailable' => l10n.proBillingUnavailable,
    'product_unavailable' => l10n.proProductUnavailable,
    _ => l10n.proPurchaseFailed,
  };
}

Future<void> purchaseProFromSettings(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final entitlements = AppScope.of(context).entitlements;
  if (entitlements == null) {
    await showBillingMessage(context, message: l10n.proBillingUnavailable);
    return;
  }
  final started = await entitlements.buyPro();
  if (!context.mounted) return;
  if (!started) {
    await showBillingMessage(
      context,
      message: billingErrorMessage(l10n, entitlements.lastError),
    );
  }
}

Future<void> restorePurchasesFromSettings(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final entitlements = AppScope.of(context).entitlements;
  if (entitlements == null) {
    await showBillingMessage(context, message: l10n.proBillingUnavailable);
    return;
  }
  await entitlements.restorePurchases();
  if (!context.mounted) return;
  if (entitlements.lastError != null) {
    await showBillingMessage(
      context,
      message: billingErrorMessage(l10n, entitlements.lastError),
    );
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        entitlements.isPro ? l10n.proRestoreSuccess : l10n.proRestoreNone,
      ),
    ),
  );
}
