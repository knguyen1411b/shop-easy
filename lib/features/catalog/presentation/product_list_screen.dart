import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_easy_logo.dart';
import 'package:shop_easy/core/widgets/shop_state_view.dart';
import 'package:shop_easy/features/cart/application/cart_controller.dart';
import 'package:shop_easy/features/cart/presentation/cart_screen.dart';
import 'package:shop_easy/features/catalog/presentation/product_detail_screen.dart';

import '../application/catalog_controller.dart';
import '../domain/product.dart';
import 'widgets/catalog_intro.dart';
import 'widgets/product_grid.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, required this.cart, this.onOpenProfile});

  final CartController cart;
  final VoidCallback? onOpenProfile;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  CatalogController? _catalog;
  Timer? _debounceTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_catalog != null) return;
    _catalog = CatalogController(AppDependencies.of(context).products)..load();
  }

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _catalog?.search(value);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _debounceTimer?.cancel();
    _catalog?.search('');
  }

  void _onSelectCategory(String category) {
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
      _debounceTimer?.cancel();
    }
    _catalog?.selectCategory(category);
  }

  void _openCart() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CartScreen(controller: widget.cart),
      ),
    );
  }

  void _openProduct(Product product) {
    final catalog = _catalog;
    if (catalog == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (detailContext) => ProductDetailScreen(
          product: product,
          isFavorite: catalog.isFavorite(product.id),
          onFavorite: () => catalog.toggleFavorite(product.id),
          onAddToCart: () => widget.cart.add(product),
          onBuyNow: () {
            widget.cart.add(product);
            Navigator.pop(detailContext);
            _openCart();
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _catalog?.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = _catalog!;
    return Scaffold(
      appBar: AppBar(
        title: MediaQuery.sizeOf(context).width >= 1100
            ? const Text('Cửa hàng')
            : const SizedBox(
                width: 148,
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  child: ShopEasyLogo(),
                ),
              ),
        actions: [
          ListenableBuilder(
            listenable: widget.cart,
            builder: (context, _) {
              final count = widget.cart.totals.count;
              return IconButton(
                tooltip: 'Giỏ hàng: $count sản phẩm',
                onPressed: _openCart,
                icon: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              );
            },
          ),
          if (widget.onOpenProfile != null)
            IconButton(
              tooltip: 'Hồ sơ',
              onPressed: widget.onOpenProfile,
              icon: const Icon(Icons.person_outline),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 1160,
          child: ListenableBuilder(
            listenable: catalog,
            builder: (context, _) {
              final products = catalog.products;
              return RefreshIndicator(
                onRefresh: () => catalog.load(refreshCategories: false),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CatalogIntro(
                              imageUrl: products.isEmpty
                                  ? null
                                  : products.first.imageUrl,
                            ),
                            const SizedBox(height: 24),
                            _CatalogSearchBar(
                              controller: _searchController,
                              focusNode: _searchFocus,
                              onChanged: _onSearchChanged,
                              onClear: _clearSearch,
                            ),
                            const SizedBox(height: 16),
                            _CategoryFilterBar(
                              categories: catalog.categories,
                              selectedCategory: catalog.currentCategory,
                              onSelected: _onSelectCategory,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              '${catalog.total} sản phẩm',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                    if (catalog.isLoading)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (catalog.error != null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: ShopStateView(
                          icon: Icons.cloud_off_outlined,
                          title: catalog.error!,
                          actionLabel: 'Thử lại',
                          onAction: catalog.load,
                        ),
                      )
                    else if (products.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: ShopStateView(
                          icon: Icons.search_off,
                          title: 'Không tìm thấy sản phẩm phù hợp.',
                          subtitle: 'Thử tên khác hoặc chọn danh mục khác.',
                        ),
                      )
                    else ...[
                      SliverToBoxAdapter(
                        child: ProductGrid(
                          products: products,
                          isFavorite: catalog.isFavorite,
                          onOpen: _openProduct,
                          onFavorite: catalog.toggleFavorite,
                          onAddToCart: (product) {
                            widget.cart.add(product);
                            AppNotice.message(
                              context,
                              'Đã thêm ${product.name} vào giỏ',
                            );
                          },
                        ),
                      ),
                      if (catalog.hasMore || catalog.isLoadingMore)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: catalog.isLoadingMore
                                  ? const CircularProgressIndicator()
                                  : OutlinedButton.icon(
                                      onPressed: catalog.loadMore,
                                      icon: const Icon(Icons.expand_more),
                                      label: const Text('Xem thêm sản phẩm'),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CatalogSearchBar extends StatelessWidget {
  const _CatalogSearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Tìm sản phẩm bạn cần...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Xóa tìm kiếm',
                    onPressed: onClear,
                    icon: const Icon(Icons.close, size: 18),
                  ),
          ),
        ),
      );
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final category in categories)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              showCheckmark: false,
              label: Text(category),
              selected: selectedCategory == category,
              onSelected: (_) => onSelected(category),
            ),
          ),
      ],
    ),
  );
}
