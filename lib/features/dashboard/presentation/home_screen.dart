import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../l10n/app_localizations.dart';
import '../../products/application/products_controller.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_list_tile.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ProductsController? _controller;
  late Future<_DashboardData> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = AppScope.of(context).products;
    if (!identical(_controller, controller)) {
      _controller?.removeListener(_onProductsChanged);
      _controller = controller;
      _controller!.addListener(_onProductsChanged);
      _future = _load();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onProductsChanged);
    super.dispose();
  }

  void _onProductsChanged() {
    if (!mounted) return;
    setState(() => _future = _load());
  }

  Future<_DashboardData> _load() async {
    final expiringSoonDays = AppScope.of(context).settings.expiringSoonDays;
    final items = await _controller!.listProducts();
    final today = CalendarDate.today();
    var active = 0;
    var expiring = 0;
    var expired = 0;
    final upcoming = <Product>[];

    for (final product in items) {
      final status = WarrantyCalculator.determineStatus(
        mode: product.warrantyMode,
        expiryDate: product.warrantyExpiryDate,
        today: today,
        expiringSoonDays: expiringSoonDays,
      );
      switch (status) {
        case WarrantyStatus.active:
          active++;
        case WarrantyStatus.expiringSoon:
          expiring++;
          upcoming.add(product);
        case WarrantyStatus.expired:
          expired++;
        case WarrantyStatus.noWarranty:
        case WarrantyStatus.unknown:
          break;
      }
    }

    upcoming.sort((a, b) {
      final ae = a.warrantyExpiryDate;
      final be = b.warrantyExpiryDate;
      if (ae == null && be == null) return 0;
      if (ae == null) return 1;
      if (be == null) return -1;
      return ae.compareTo(be);
    });

    return _DashboardData(
      total: items.length,
      active: active,
      expiring: expiring,
      expired: expired,
      upcoming: upcoming.take(5).toList(growable: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return Center(child: Text(l10n.loadingLabel));
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.errorGeneric, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _onProductsChanged,
                      child: Text(l10n.retryAction),
                    ),
                  ],
                ),
              ),
            );
          }

          final data = snapshot.data!;
          if (data.total == 0) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 48),
                Text(
                  l10n.homeEmptyTitle,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(l10n.homeEmptyBody, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                Center(
                  child: FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.productNew),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addProductAction),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SummaryCard(label: l10n.homeSummaryTotal, value: data.total),
                  _SummaryCard(
                    label: l10n.homeSummaryActive,
                    value: data.active,
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryExpiring,
                    value: data.expiring,
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryExpired,
                    value: data.expired,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                l10n.homeUpcomingTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (data.upcoming.isEmpty)
                Text(l10n.homeUpcomingEmpty)
              else
                ...data.upcoming.map(
                  (product) => ProductListTile(
                    product: product,
                    expiringSoonDays: AppScope.of(context)
                        .settings
                        .expiringSoonDays,
                    onTap: () =>
                        context.push(AppRoutes.productDetails(product.id)),
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.productNew),
                icon: const Icon(Icons.add),
                label: Text(l10n.addProductAction),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.total,
    required this.active,
    required this.expiring,
    required this.expired,
    required this.upcoming,
  });

  final int total;
  final int active;
  final int expiring;
  final int expired;
  final List<Product> upcoming;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 150,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
          color: scheme.surfaceContainerLowest,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                NumberFormat.decimalPattern(
                  Localizations.localeOf(context).toString(),
                ).format(value),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
