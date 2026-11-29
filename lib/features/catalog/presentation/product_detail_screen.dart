import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_network_image.dart';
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
  void didUpdateWidget(covariant ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }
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
              final gallery = _ProductGallery(
                product: product,
                height: wide ? 460 : 320,
                pageController: _pageController,
                currentIndex: _imageIndex,
                onPageChanged: (index) => setState(() => _imageIndex = index),
              );
              final info = _ProductInfoCard(
                product: product,
                expanded: _expanded,
                onToggleExpanded: () => setState(() => _expanded = !_expanded),
              );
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
}

class _ProductInfoCard extends StatelessWidget {
  const _ProductInfoCard({
    required this.product,
    required this.expanded,
    required this.onToggleExpanded,
  });

  final Product product;
  final bool expanded;
  final VoidCallback onToggleExpanded;

  static const _collapsedLines = 6;
  static const _descriptionStyle = TextStyle(
    height: 1.8,
    color: ShopTheme.muted,
  );

  @override
  Widget build(BuildContext context) => ShopSurface(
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
            const Icon(Icons.star_rounded, size: 18, color: ShopTheme.warning),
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
        Text('Mô tả sản phẩm', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final painter = TextPainter(
              text: TextSpan(
                text: product.description,
                style: DefaultTextStyle.of(context).style
                    .merge(_descriptionStyle),
              ),
              maxLines: _collapsedLines,
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
            )..layout(maxWidth: constraints.maxWidth);
            final exceedsLimit = painter.didExceedMaxLines;
            painter.dispose();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.description,
                  maxLines: expanded ? null : _collapsedLines,
                  overflow: expanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: _descriptionStyle,
                ),
                if (exceedsLimit || expanded)
                  TextButton(
                    onPressed: onToggleExpanded,
                    child: Text(expanded ? 'Thu gọn' : 'Xem thêm'),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _ProductGallery extends StatelessWidget {
  const _ProductGallery({
    required this.product,
    required this.height,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final Product product;
  final double height;
  final PageController pageController;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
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
                      controller: pageController,
                      itemCount: images.length,
                      onPageChanged: onPageChanged,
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
                    for (var index = 0; index < images.length; index++)
                      Semantics(
                        label: 'Ảnh ${index + 1}',
                        selected: currentIndex == index,
                        button: true,
                        child: InkWell(
                          onTap: () => pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Container(
                              width: currentIndex == index ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: currentIndex == index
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
