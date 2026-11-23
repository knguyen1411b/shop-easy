import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shop_easy/app/app_dependencies.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_easy_logo.dart';
import 'package:shop_easy/features/cart/presentation/cart_screen.dart';
import 'package:shop_easy/features/catalog/presentation/product_detail_screen.dart';
import 'package:shop_easy/features/profile/presentation/profile_screen.dart';
import 'package:shop_easy/features/settings/presentation/settings_screen.dart';

import '../../cart/application/cart_controller.dart';
import '../application/catalog_controller.dart';
import '../domain/product.dart';
import 'widgets/catalog_intro.dart';
import 'widgets/product_grid.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  late final CatalogController _catalog;
  final _cart = CartController();
  bool _initialized = false;
  Timer? _debounceTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _catalog = CatalogController(AppDependencies.of(context).products);
    _catalog.load();
    _catalog.addListener(_refresh);
    _cart.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  int _selectedIndex = 0;

  int get _cartCount => _cart.totals.count;

  void _onSearchChanged(String value) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _catalog.search(value);
    });
    setState(() {});
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _catalog.removeListener(_refresh);
    _catalog.dispose();
    _cart.removeListener(_refresh);
    _cart.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _showCart() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => _buildCart()),
    );
  }

  Widget _buildCart() => CartScreen(controller: _cart);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final extended = MediaQuery.sizeOf(context).width >= 1100;
    final pages = IndexedStack(
      index: _selectedIndex,
      children: [
        _buildCatalog(context),
        ProfileScreen(onOpenSettings: () => setState(() => _selectedIndex = 2)),
        SettingsScreen(onBack: () => setState(() => _selectedIndex = 0)),
      ],
    );
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _selectedIndex,
              extended: extended,
              minExtendedWidth: 216,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(12, 24, 12, 32),
                child: extended
                    ? const SizedBox(
                        width: 164,
                        child: FittedBox(child: ShopEasyLogo()),
                      )
                    : const Icon(
                        Icons.shopping_bag_outlined,
                        color: ShopTheme.primary,
                        size: 30,
                      ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: Text('Sản phẩm'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: Text('Hồ sơ'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Cài đặt'),
                ),
              ],
            ),
          Expanded(child: pages),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() => _selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Sản phẩm',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Hồ sơ',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Cài đặt',
                ),
              ],
            ),
    );
  }

  void _showProduct(Product product) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (detailContext) => ProductDetailScreen(
          product: product,
          isFavorite: _catalog.isFavorite(product.id),
          onFavorite: () => _catalog.toggleFavorite(product.id),
          onAddToCart: () => _cart.add(product),
          onBuyNow: () {
            _cart.add(product);
            Navigator.pop(detailContext);
            _showCart();
          },
        ),
      ),
    );
  }

  Widget _buildCatalog(BuildContext context) {
    final products = _catalog.products;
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
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              tooltip: 'Giỏ hàng: $_cartCount sản phẩm',
              onPressed: _showCart,
              icon: Badge(
                isLabelVisible: _cartCount > 0,
                label: Text('$_cartCount'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 1160,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CatalogIntro(
                        imageUrl: _catalog.products.isEmpty
                            ? null
                            : _catalog.products.first.imageUrl,
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: _onSearchChanged,
                        decoration: InputDecoration(
                          hintText: 'Tìm sản phẩm bạn cần...',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Xóa tìm kiếm',
                                  onPressed: () {
                                    _searchController.clear();
                                    _debounceTimer?.cancel();
                                    _catalog.search('');
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final category in _catalog.categories)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  showCheckmark: false,
                                  label: Text(category),
                                  selected:
                                      _catalog.currentCategory == category,
                                  onSelected: (_) =>
                                      _catalog.selectCategory(category),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '${_catalog.total} sản phẩm',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              if (_catalog.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_catalog.error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 36,
                          color: ShopTheme.muted,
                        ),
                        const SizedBox(height: 16),
                        Text(_catalog.error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _catalog.load,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (products.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 40,
                            color: ShopTheme.muted,
                          ),
                          SizedBox(height: 16),
                          Text('Không tìm thấy sản phẩm phù hợp.'),
                          SizedBox(height: 8),
                          Text(
                            'Thử tên khác hoặc chọn danh mục khác.',
                            style: TextStyle(color: ShopTheme.muted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: ProductGrid(
                    products: products,
                    isFavorite: _catalog.isFavorite,
                    onOpen: _showProduct,
                    onFavorite: _catalog.toggleFavorite,
                    onAddToCart: (product) {
                      _cart.add(product);
                      AppNotice.show(
                        context,
                        Text('Đã thêm ${product.name} vào giỏ'),
                      );
                    },
                  ),
                ),
                if (_catalog.hasMore || _catalog.isLoadingMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: _catalog.isLoadingMore
                            ? const CircularProgressIndicator()
                            : OutlinedButton.icon(
                                onPressed: _catalog.loadMore,
                                icon: const Icon(Icons.expand_more),
                                label: const Text('Xem thêm sản phẩm'),
                              ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
