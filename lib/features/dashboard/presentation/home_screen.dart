import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/banner_ad_slot.dart';
import '../../products/application/products_controller.dart';
import '../../products/domain/product.dart';
import '../../products/presentation/product_list_tile.dart';
import '../../products/presentation/products_filter_request.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  ProductsController? _controller;
  late Future<_DashboardData> _future;
  int _loadToken = 0;
  ModalRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) {
        appRouteObserver.unsubscribe(this);
      }
      _route = route;
      if (route is PageRoute) {
        appRouteObserver.subscribe(this, route);
      }
    }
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
    if (_route != null) {
      appRouteObserver.unsubscribe(this);
    }
    _controller?.removeListener(_onProductsChanged);
    super.dispose();
  }

  @override
  void didPopNext() {
    _onProductsChanged();
  }

  void _onProductsChanged() {
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final next = _load();
    setState(() {
      _loadToken++;
      _future = next;
    });
    await next;
  }

  Future<_DashboardData> _load() async {
    final expiringSoonDays = AppScope.of(context).settings.expiringSoonDays;
    final results = await Future.wait([
      _controller!.listProducts(),
      _controller!.listProducts(archivedOnly: true),
    ]);
    final items = results[0];
    final archived = results[1];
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
      archived: archived.length,
      upcoming: upcoming.take(5).toList(growable: false),
    );
  }

  void _openProducts({WarrantyStatus? status}) {
    ProductsFilterRequest.request(status);
    context.go(AppRoutes.products);
  }

  void _openArchive() {
    context.push(AppRoutes.archive);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      bottomNavigationBar: const BannerAdSlot(),
      body: FutureBuilder<_DashboardData>(
        key: ValueKey(_loadToken),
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
          if (data.total == 0 && data.archived == 0) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: ScreenInsets.scroll(
                  context: context,
                  horizontal: 24,
                  top: 24,
                  bottom: 24,
                ),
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
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: ScreenInsets.scroll(context: context),
              children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SummaryCard(
                    label: l10n.homeSummaryTotal,
                    value: data.total,
                    tone: _SummaryTone.total,
                    onTap: () => _openProducts(),
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryActive,
                    value: data.active,
                    tone: _SummaryTone.active,
                    onTap: () =>
                        _openProducts(status: WarrantyStatus.active),
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryExpiring,
                    value: data.expiring,
                    tone: _SummaryTone.expiring,
                    onTap: () =>
                        _openProducts(status: WarrantyStatus.expiringSoon),
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryExpired,
                    value: data.expired,
                    tone: _SummaryTone.expired,
                    onTap: () =>
                        _openProducts(status: WarrantyStatus.expired),
                  ),
                  _SummaryCard(
                    label: l10n.homeSummaryArchived,
                    value: data.archived,
                    tone: _SummaryTone.archived,
                    onTap: _openArchive,
                  ),
                ],
              ),
              if (data.total > 0) ...[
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
                      expiringSoonDays: AppScope.of(
                        context,
                      ).settings.expiringSoonDays,
                      onTap: () =>
                          context.push(AppRoutes.productDetails(product.id)),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push(AppRoutes.productNew),
                icon: const Icon(Icons.add),
                label: Text(l10n.addProductAction),
              ),
            ],
            ),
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
    required this.archived,
    required this.upcoming,
  });

  final int total;
  final int active;
  final int expiring;
  final int expired;
  final int archived;
  final List<Product> upcoming;
}

enum _SummaryTone { total, active, expiring, expired, archived }

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.tone,
    required this.onTap,
  });

  final String label;
  final int value;
  final _SummaryTone tone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = _toneColors(tone, isDark: isDark);
    return SizedBox(
      width: 150,
      child: Material(
        color: colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.foreground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  NumberFormat.decimalPattern(
                    Localizations.localeOf(context).toString(),
                  ).format(value),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

({Color background, Color border, Color foreground}) _toneColors(
  _SummaryTone tone, {
  required bool isDark,
}) {
  return switch (tone) {
    _SummaryTone.total => (
      background: isDark
          ? const Color(0xFF1A3A45)
          : const Color(0xFFE3F2FD),
      border: isDark ? const Color(0xFF4FC3F7) : const Color(0xFF90CAF9),
      foreground: isDark ? const Color(0xFF81D4FA) : const Color(0xFF1565C0),
    ),
    _SummaryTone.active => (
      background: isDark
          ? const Color(0xFF1B3D2F)
          : const Color(0xFFE8F5E9),
      border: isDark ? const Color(0xFF81C784) : const Color(0xFFA5D6A7),
      foreground: isDark ? const Color(0xFFA5D6A7) : const Color(0xFF2E7D32),
    ),
    _SummaryTone.expiring => (
      background: isDark
          ? const Color(0xFF3E3420)
          : const Color(0xFFFFF8E1),
      border: isDark ? const Color(0xFFFFD54F) : const Color(0xFFFFE082),
      foreground: isDark ? const Color(0xFFFFD54F) : const Color(0xFFF9A825),
    ),
    _SummaryTone.expired => (
      background: isDark
          ? const Color(0xFF3E2222)
          : const Color(0xFFFFEBEE),
      border: isDark ? const Color(0xFFFF8A80) : const Color(0xFFEF9A9A),
      foreground: isDark ? const Color(0xFFFF8A80) : const Color(0xFFC62828),
    ),
    _SummaryTone.archived => (
      background: isDark
          ? const Color(0xFF2A2A2A)
          : const Color(0xFFF5F5F5),
      border: isDark ? const Color(0xFF9E9E9E) : const Color(0xFFBDBDBD),
      foreground: isDark ? const Color(0xFFBDBDBD) : const Color(0xFF616161),
    ),
  };
}
