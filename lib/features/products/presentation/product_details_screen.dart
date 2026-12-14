import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_input.dart';
import '../application/products_controller.dart';
import '../domain/product.dart';
import 'attachment_section.dart';
import 'product_l10n.dart';
import 'product_photos_section.dart';
import 'product_share.dart';
import 'warranty_status_chip.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({required this.productId, super.key});

  final String productId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  ProductsController? _controller;
  late Future<Product?> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = AppScope.of(context).products;
    if (!identical(_controller, controller)) {
      _controller?.removeListener(_reload);
      _controller = controller;
      _controller!.addListener(_reload);
      _future = _controller!.getProduct(widget.productId);
    }
  }

  @override
  void dispose() {
    final products = _controller;
    products?.removeListener(_reload);
    _controller = null;
    super.dispose();
    // Shell tabs (Home / My stuff) stay mounted under this overlay — nudge them.
    products?.refresh();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _future = _controller!.getProduct(widget.productId);
    });
  }

  Future<void> _delete(Product product) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProductTitle),
        content: Text(l10n.deleteProductBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.archiveAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _controller!.archiveProduct(product.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.productDeleted)));
      context.go(AppRoutes.products);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.detailsTitle),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final products = AppScope.of(context).products;
            products.refresh();
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.products);
            }
          },
        ),
        actions: [
          IconButton(
            tooltip: l10n.shareProductAction,
            onPressed: () async {
              final product = await _future;
              if (!context.mounted || product == null) return;
              try {
                await shareProduct(
                  product: product,
                  l10n: l10n,
                  localeName: Localizations.localeOf(context).toString(),
                  expiringSoonDays: AppScope.of(context).settings.expiringSoonDays,
                );
              } catch (_) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.errorGeneric)),
                );
              }
            },
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: l10n.editProductAction,
            onPressed: () =>
                context.push(AppRoutes.productEdit(widget.productId)),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: BottomSafeArea(
        child: FutureBuilder<Product?>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return Center(child: Text(l10n.loadingLabel));
            }
            if (snapshot.hasError || snapshot.data == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.errorGeneric, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.go(AppRoutes.products),
                        child: Text(l10n.closeAction),
                      ),
                    ],
                  ),
                ),
              );
            }

            final product = snapshot.data!;
            final today = CalendarDate.today();
            final expiringSoonDays = AppScope.of(context)
                .settings
                .expiringSoonDays;
            final status = WarrantyCalculator.determineStatus(
              mode: product.warrantyMode,
              expiryDate: product.warrantyExpiryDate,
              today: today,
              expiringSoonDays: expiringSoonDays,
            );
            final evaluation = WarrantyCalculator.evaluate(
              WarrantyInput(
                productName: product.name,
                purchaseDate: product.purchaseDate,
                mode: product.warrantyMode,
                durationValue: product.warrantyDurationValue,
                durationUnit: product.warrantyDurationUnit,
                manualExpiryDate: product.warrantyExpiryDate,
              ),
              today: today,
              expiringSoonDays: expiringSoonDays,
            );

            return ListView(
              padding: ScreenInsets.scroll(context: context),
              children: [
                ProductPhotosSection(
                  productId: product.id,
                  attachments: product.attachments,
                  largeGallery: true,
                ),
                const SizedBox(height: 16),
                Text(
                  product.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                WarrantyStatusChip(status: status),
                const SizedBox(height: 16),
                _DetailRow(
                  label: l10n.fieldCategory,
                  value: categoryLabel(l10n, product.categoryId),
                ),
                if (product.brand != null)
                  _DetailRow(label: l10n.fieldBrand, value: product.brand!),
                if (product.model != null)
                  _DetailRow(label: l10n.fieldModel, value: product.model!),
                if (product.serialNumber != null)
                  _DetailRow(
                    label: l10n.fieldSerialNumber,
                    value: product.serialNumber!,
                  ),
                _DetailRow(
                  label: l10n.fieldPurchaseDate,
                  value: dateFormat.format(
                    product.purchaseDate.toDateTimeLocal(),
                  ),
                ),
                if (product.purchasePriceMinor != null)
                  _DetailRow(
                    label: l10n.fieldPurchasePrice,
                    value:
                        '${(product.purchasePriceMinor! / 100).toStringAsFixed(2)} ${product.currencyCode ?? ''}'
                            .trim(),
                  ),
                if (product.sellerName != null)
                  _DetailRow(
                    label: l10n.fieldSellerName,
                    value: product.sellerName!,
                  ),
                if (product.sellerPhone != null)
                  _DetailRow(
                    label: l10n.fieldSellerPhone,
                    value: product.sellerPhone!,
                  ),
                if (product.sellerAddress != null)
                  _DetailRow(
                    label: l10n.fieldSellerAddress,
                    value: product.sellerAddress!,
                  ),
                _DetailRow(
                  label: l10n.fieldWarrantyMode,
                  value: warrantyModeLabel(l10n, product.warrantyMode),
                ),
                if (product.warrantyDurationValue != null &&
                    product.warrantyDurationUnit != null)
                  _DetailRow(
                    label: l10n.fieldDurationValue,
                    value:
                        '${product.warrantyDurationValue} ${durationUnitLabel(l10n, product.warrantyDurationUnit!)}',
                  ),
                if (product.warrantyExpiryDate != null)
                  _DetailRow(
                    label: l10n.fieldExpiryPreview,
                    value: dateFormat.format(
                      product.warrantyExpiryDate!.toDateTimeLocal(),
                    ),
                  ),
                if (evaluation.daysRemaining != null)
                  _DetailRow(
                    label: l10n.homeSummaryExpiring,
                    value: l10n.daysRemaining(evaluation.daysRemaining!),
                  ),
                _DetailRow(
                  label: l10n.fieldReminderEnabled,
                  value: product.reminderEnabled
                      ? product.reminderOffsetsDays.join(', ')
                      : '—',
                ),
                if (product.warrantyNotes != null)
                  _DetailRow(
                    label: l10n.fieldWarrantyNotes,
                    value: product.warrantyNotes!,
                  ),
                if (product.notes != null)
                  _DetailRow(label: l10n.fieldNotes, value: product.notes!),
                const SizedBox(height: 16),
                AttachmentSection(
                  productId: product.id,
                  attachments: product.attachments,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.expiryExplanation,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.push(AppRoutes.productEdit(product.id)),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.editProductAction),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _delete(product),
                  icon: const Icon(Icons.archive_outlined),
                  label: Text(l10n.archiveAction),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
