import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'product_service.dart';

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
  final _pageCtrl = PageController();
  int _imageIndex = 0;
  bool _expanded = false;
  late bool _isFavorite = widget.isFavorite;

  @override
  void didUpdateWidget(covariant ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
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
              final gallery = _buildGallery(product, wide ? 460 : 320);
              final info = _buildInfo(context, product);
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: gallery),
                          const SizedBox(width: 24),
                          Expanded(child: info),
                        ],
                      )
                    : Column(
                        children: [gallery, const SizedBox(height: 20), info],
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
                        AppNotice.message(
                          context,
                          'Đã thêm sản phẩm vào giỏ hàng',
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

  Widget _buildInfo(BuildContext context, Product product) {
    const descStyle = TextStyle(height: 1.8, color: ShopTheme.muted);
    return ShopSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.category,
            style: const TextStyle(color: ShopTheme.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.star_rounded,
                size: 18,
                color: ShopTheme.warning,
              ),
              Text('${product.rating.toStringAsFixed(1)} / 5'),
              Text(
                '(${product.reviewCount} đánh giá)',
                style: const TextStyle(color: ShopTheme.muted, fontSize: 12),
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
          LayoutBuilder(
            builder: (context, constraints) {
              final painter = TextPainter(
                text: TextSpan(
                  text: product.description,
                  style: DefaultTextStyle.of(context).style.merge(descStyle),
                ),
                maxLines: 6,
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
              )..layout(maxWidth: constraints.maxWidth);
              final isLong = painter.didExceedMaxLines;
              painter.dispose();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.description,
                    maxLines: _expanded ? null : 6,
                    overflow: _expanded
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                    style: descStyle,
                  ),
                  if (isLong || _expanded)
                    TextButton(
                      onPressed: () => setState(() => _expanded = !_expanded),
                      child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGallery(Product product, double height) {
    final images = product.imageUrls;
    return ShopSurface(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ShopTheme.radius),
        child: Column(
          children: [
            SizedBox(
              height: height,
              child: images.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: ShopTheme.muted,
                      ),
                    )
                  : PageView.builder(
                      controller: _pageCtrl,
                      itemCount: images.length,
                      onPageChanged: (i) => setState(() => _imageIndex = i),
                      itemBuilder: (context, index) => ShopNetworkImage(
                        url: images[index],
                        semanticLabel: '${product.name}, ảnh ${index + 1}',
                        fallbackIconSize: 48,
                      ),
                    ),
            ),
            if (images.length > 1)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < images.length; i++)
                      Semantics(
                        label: 'Ảnh ${i + 1}',
                        selected: _imageIndex == i,
                        button: true,
                        child: InkWell(
                          onTap: () => _pageCtrl.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Container(
                              width: _imageIndex == i ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: _imageIndex == i
                                    ? ShopTheme.primary
                                    : ShopTheme.border,
                                borderRadius: BorderRadius.circular(
                                  ShopTheme.controlRadius,
                                ),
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
}
