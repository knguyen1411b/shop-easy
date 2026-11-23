import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../domain/product.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
    required this.onBuyNow,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _pageController = PageController();
  int _imageIndex = 0;
  bool _expanded = false;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Chi tiết sản phẩm'),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              widget.onFavorite();
            },
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? ShopTheme.primary : ShopTheme.muted,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 1160,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 800;
              final info = ShopSurface(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.category,
                      style: const TextStyle(
                        color: ShopTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: Color(0xFF986515),
                        ),
                        Text('${product.rating.toStringAsFixed(1)} / 5'),
                        Text(
                          '(${product.reviewCount} đánh giá)',
                          style: const TextStyle(
                            color: ShopTheme.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Divider(height: 1),
                    ),
                    Text(
                      formatPrice(product.price),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    if (product.originalPrice > product.price)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          formatPrice(product.originalPrice),
                          style: const TextStyle(
                            color: ShopTheme.muted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    Text(
                      'Mô tả sản phẩm',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.description,
                      maxLines: _expanded ? null : 6,
                      overflow: _expanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                      style: const TextStyle(
                        height: 1.8,
                        color: ShopTheme.muted,
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _expanded = !_expanded),
                      child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
                    ),
                  ],
                ),
              );
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _gallery(460)),
                          const SizedBox(width: 24),
                          Expanded(child: info),
                        ],
                      )
                    : Column(
                        children: [
                          _gallery(320),
                          const SizedBox(height: 20),
                          info,
                        ],
                      ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        child: SafeArea(
          top: false,
          child: PageWidth(
            maxWidth: 1160,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        widget.onAddToCart();
                        AppNotice.show(
                          context,
                          const Text('Đã thêm sản phẩm vào giỏ hàng'),
                        );
                      },
                      child: const Text('Thêm vào giỏ'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: widget.onBuyNow,
                      child: const Text('Mua ngay'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gallery(double height) => ShopSurface(
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Column(
        children: [
          SizedBox(
            height: height,
            child: widget.product.imageUrls.isEmpty
                ? const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                      color: ShopTheme.muted,
                    ),
                  )
                : PageView.builder(
                    controller: _pageController,
                    itemCount: widget.product.imageUrls.length,
                    onPageChanged: (index) =>
                        setState(() => _imageIndex = index),
                    itemBuilder: (context, index) => Image.network(
                      widget.product.imageUrls[index],
                      fit: BoxFit.cover,
                      semanticLabel: '${widget.product.name}, ảnh ${index + 1}',
                      errorBuilder: (_, error, stack) => const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 48,
                          color: ShopTheme.muted,
                        ),
                      ),
                    ),
                  ),
          ),
          if (widget.product.imageUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (
                    var index = 0;
                    index < widget.product.imageUrls.length;
                    index++
                  )
                    Semantics(
                      label: 'Ảnh ${index + 1}',
                      selected: _imageIndex == index,
                      button: true,
                      child: InkWell(
                        onTap: () => _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOut,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Container(
                            width: _imageIndex == index ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _imageIndex == index
                                  ? ShopTheme.primary
                                  : ShopTheme.border,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}
