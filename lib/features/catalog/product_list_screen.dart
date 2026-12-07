import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/shop_app.dart';
import '../../core/formatters.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import '../cart/cart_controller.dart';
import '../cart/cart_screen.dart';
import 'product.dart';
import 'product_detail_screen.dart';
import 'product_service.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key, required this.cart, this.onOpenProfile});

  final CartController cart;
  final VoidCallback? onOpenProfile;

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  CatalogController? _catalog;
  Timer? _debounce;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _catalog ??= CatalogController(AppDependencies.of(context).products)
      ..load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _catalog?.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _catalog?.search(value),
    );
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _debounce?.cancel();
    _catalog?.search('');
  }

  void _selectCategory(String category) {
    if (_searchCtrl.text.isNotEmpty) {
      _searchCtrl.clear();
      _debounce?.cancel();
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
                            _CatalogIntro(
                              imageUrl: products.isEmpty
                                  ? null
                                  : products.first.imageUrl,
                            ),
                            const SizedBox(height: 24),
                            ValueListenableBuilder<TextEditingValue>(
                              valueListenable: _searchCtrl,
                              builder: (context, value, _) => TextField(
                                controller: _searchCtrl,
                                focusNode: _searchFocus,
                                onChanged: _onSearchChanged,
                                decoration: InputDecoration(
                                  hintText: 'Tìm sản phẩm bạn cần...',
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 20,
                                  ),
                                  suffixIcon: value.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Xóa tìm kiếm',
                                          onPressed: _clearSearch,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final category in catalog.categories)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        showCheckmark: false,
                                        label: Text(category),
                                        selected:
                                            catalog.currentCategory == category,
                                        onSelected: (_) =>
                                            _selectCategory(category),
                                      ),
                                    ),
                                ],
                              ),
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
                        child: _buildGrid(context, products, catalog),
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

  Widget _buildGrid(
    BuildContext context,
    List<Product> products,
    CatalogController catalog,
  ) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 950
          ? 4
          : constraints.maxWidth >= 650
          ? 3
          : 2;
      final width = (constraints.maxWidth - 40 - 16 * (columns - 1)) / columns;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          mainAxisExtent: width / 1.05 + 60 + 142 * scale,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return _ProductCard(
            key: ValueKey(product.id),
            product: product,
            isFavorite: catalog.isFavorite(product.id),
            onTap: () => _openProduct(product),
            onFavorite: () => catalog.toggleFavorite(product.id),
            onAddToCart: () {
              widget.cart.add(product);
              AppNotice.message(context, 'Đã thêm ${product.name} vào giỏ');
            },
          );
        },
      );
    },
  );
}

class _CatalogIntro extends StatelessWidget {
  const _CatalogIntro({this.imageUrl});
  final String? imageUrl;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final small = constraints.maxWidth < 600;
      return Container(
        padding: EdgeInsets.all(small ? 16 : 28),
        decoration: BoxDecoration(
          color: ShopTheme.softBlue,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Khám phá điều bạn thích.',
                    style: TextStyle(
                      fontSize: small ? 21 : 32,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: ShopTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Điện tử, thời trang và phụ kiện',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.7,
                      color: ShopTheme.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (imageUrl != null && imageUrl!.isNotEmpty) ...[
              SizedBox(width: small ? 16 : 36),
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ShopNetworkImage(
                  url: imageUrl!,
                  width: small ? 92 : 200,
                  height: small ? 108 : 164,
                  semanticLabel: 'Sản phẩm ShopEasy',
                  placeholderColor: ShopTheme.background,
                ),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onTap,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final discount = product.discountPercent;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.05,
                  child: ShopNetworkImage(
                    url: product.imageUrl,
                    semanticLabel: product.name,
                  ),
                ),
                if (discount > 0)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ShopTheme.surface,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '-$discount%',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: ShopTheme.primary,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: IconButton.filledTonal(
                    tooltip: isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
                    style: IconButton.styleFrom(
                      backgroundColor: ShopTheme.surface,
                    ),
                    onPressed: onFavorite,
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: 19,
                      color: isFavorite ? ShopTheme.primary : ShopTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: ShopTheme.warning,
                        ),
                        Text(
                          '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                          style: const TextStyle(
                            fontSize: 12,
                            color: ShopTheme.muted,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatPrice(product.price),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      product.originalPrice > product.price
                          ? formatPrice(product.originalPrice)
                          : ' ',
                      style: const TextStyle(
                        fontSize: 12,
                        color: ShopTheme.muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: onAddToCart,
                      style: FilledButton.styleFrom(
                        backgroundColor: ShopTheme.softBlue,
                        foregroundColor: ShopTheme.primary,
                        minimumSize: const Size(44, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      child: const Text('Thêm vào giỏ', maxLines: 1),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
