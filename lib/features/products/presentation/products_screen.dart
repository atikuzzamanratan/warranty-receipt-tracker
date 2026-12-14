import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_scope.dart';
import '../../../app/router/app_router.dart';
import '../../../core/ui/screen_insets.dart';
import '../../../l10n/app_localizations.dart';
import '../../monetization/presentation/banner_ad_slot.dart';
import '../../warranties/domain/calendar_date.dart';
import '../../warranties/domain/warranty_calculator.dart';
import '../../warranties/domain/warranty_status.dart';
import '../application/products_controller.dart';
import '../domain/category.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';
import 'category_icons.dart';
import 'product_list_tile.dart';
import 'product_l10n.dart';
import 'products_filter_request.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> with RouteAware {
  ProductsController? _controller;
  final _searchController = TextEditingController();
  String? _categoryId;
  WarrantyStatus? _status;
  ProductSort _sort = ProductSort.updatedAtDesc;
  late Future<_ProductsViewData> _future;
  int _loadToken = 0;
  Timer? _searchDebounce;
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
      _controller?.removeListener(_reload);
      _controller = controller;
      _controller!.addListener(_reload);
      _future = _load();
    }
    if (ProductsFilterRequest.take((status) {
      _status = status;
      _categoryId = null;
      _searchController.clear();
    })) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _reload();
      });
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    if (_route != null) {
      appRouteObserver.unsubscribe(this);
    }
    _controller?.removeListener(_reload);
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didPopNext() {
    _reload();
  }

  void _reload() {
    if (!mounted) return;
    setState(() {
      _loadToken++;
      _future = _load();
    });
  }

  void _onSearchChanged(String _) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 280), _reload);
  }

  Future<_ProductsViewData> _load() async {
    final expiringSoonDays = AppScope.of(context).settings.expiringSoonDays;
    final categories = await _controller!.listCategories();
    final products = await _controller!.listProducts(
      sort: _sort,
      categoryId: _categoryId,
      searchQuery: _searchController.text,
    );
    final today = CalendarDate.today();
    final filtered = _status == null
        ? products
        : products
              .where(
                (p) =>
                    WarrantyCalculator.determineStatus(
                      mode: p.warrantyMode,
                      expiryDate: p.warrantyExpiryDate,
                      today: today,
                      expiringSoonDays: expiringSoonDays,
                    ) ==
                    _status,
              )
              .toList(growable: false);
    return _ProductsViewData(categories: categories, products: filtered);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.productsTitle)),
      bottomNavigationBar: const BannerAdSlot(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.productNew),
        icon: const Icon(Icons.add),
        label: Text(l10n.addProductAction),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.productsSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.closeAction,
                        onPressed: () {
                          _searchController.clear();
                          _reload();
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: (_) {
                _searchDebounce?.cancel();
                _reload();
              },
            ),
          ),
          FutureBuilder<_ProductsViewData>(
            key: ValueKey('filters-$_loadToken'),
            future: _future,
            builder: (context, snapshot) {
              final categories =
                  snapshot.data?.categories ?? const <ProductCategory>[];
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ActionChip(
                      label: Text(
                        '${l10n.productsFilterCategory}: '
                        '${_categoryId == null ? l10n.productsFilterAll : categoryLabel(l10n, _categoryId!)}',
                      ),
                      onPressed: () => _pickCategory(categories),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      label: Text(
                        '${l10n.productsFilterStatus}: '
                        '${_status == null ? l10n.productsFilterAll : warrantyStatusLabel(l10n, _status!)}',
                      ),
                      onPressed: _pickStatus,
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      label: Text(
                        '${l10n.productsSortLabel}: ${_sortLabel(l10n)}',
                      ),
                      onPressed: _pickSort,
                    ),
                    if (_categoryId != null ||
                        _status != null ||
                        _searchController.text.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      ActionChip(
                        label: Text(l10n.productsFilterAll),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _categoryId = null;
                            _status = null;
                            _sort = ProductSort.updatedAtDesc;
                          });
                          _reload();
                        },
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FutureBuilder<_ProductsViewData>(
              key: ValueKey('list-$_loadToken'),
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Center(child: Text(l10n.loadingLabel));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: FilledButton(
                      onPressed: _reload,
                      child: Text(l10n.retryAction),
                    ),
                  );
                }

                final products = snapshot.data!.products;
                final hasFilters =
                    _categoryId != null ||
                    _status != null ||
                    _searchController.text.trim().isNotEmpty;

                if (products.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        hasFilters
                            ? l10n.productsNoResults
                            : l10n.productsEmptyBody,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: ScreenInsets.scrollWithFab(context: context),
                  itemCount: products.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductListTile(
                      product: product,
                      index: index + 1,
                      expiringSoonDays: AppScope.of(context)
                          .settings
                          .expiringSoonDays,
                      onTap: () =>
                          context.push(AppRoutes.productDetails(product.id)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(AppLocalizations l10n) {
    return switch (_sort) {
      ProductSort.updatedAtDesc => l10n.productsSortUpdated,
      ProductSort.nameAsc => l10n.productsSortName,
      ProductSort.purchaseDateDesc => l10n.productsSortPurchaseDate,
      ProductSort.expiryDateAsc => l10n.productsSortExpiry,
    };
  }

  Future<void> _pickCategory(List<ProductCategory> categories) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<_CategoryChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          children: [
            ListTile(
              title: Text(l10n.productsFilterAll),
              onTap: () => Navigator.pop(context, const _CategoryChoice(null)),
            ),
            ...categories.map(
              (c) => ListTile(
                leading: CategoryIconBadge(categoryId: c.id, size: 36),
                title: Text(categoryLabel(l10n, c.id)),
                onTap: () => Navigator.pop(context, _CategoryChoice(c.id)),
              ),
            ),
          ],
        );
      },
    );
    if (!mounted || selected == null) return;
    setState(() => _categoryId = selected.id);
    _reload();
  }

  Future<void> _pickStatus() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<_StatusChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          children: [
            ListTile(
              title: Text(l10n.productsFilterAll),
              onTap: () => Navigator.pop(context, const _StatusChoice(null)),
            ),
            ...WarrantyStatus.values.map(
              (status) => ListTile(
                title: Text(warrantyStatusLabel(l10n, status)),
                onTap: () => Navigator.pop(context, _StatusChoice(status)),
              ),
            ),
          ],
        );
      },
    );
    if (!mounted || selected == null) return;
    setState(() => _status = selected.value);
    _reload();
  }

  Future<void> _pickSort() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<ProductSort>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return ListView(
          children: [
            for (final sort in ProductSort.values)
              ListTile(
                title: Text(switch (sort) {
                  ProductSort.updatedAtDesc => l10n.productsSortUpdated,
                  ProductSort.nameAsc => l10n.productsSortName,
                  ProductSort.purchaseDateDesc => l10n.productsSortPurchaseDate,
                  ProductSort.expiryDateAsc => l10n.productsSortExpiry,
                }),
                onTap: () => Navigator.pop(context, sort),
              ),
          ],
        );
      },
    );
    if (!mounted || selected == null) return;
    setState(() => _sort = selected);
    _reload();
  }
}

class _ProductsViewData {
  const _ProductsViewData({required this.categories, required this.products});

  final List<ProductCategory> categories;
  final List<Product> products;
}

class _StatusChoice {
  const _StatusChoice(this.value);
  final WarrantyStatus? value;
}

class _CategoryChoice {
  const _CategoryChoice(this.id);
  final String? id;
}
