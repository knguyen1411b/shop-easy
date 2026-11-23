import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.isFavorite,
    required this.onFavorite,
    required this.onAddToCart,
    this.onTap,
  });

  final VoidCallback? onTap;
  final String name;
  final String imageUrl;
  final int price;
  final int originalPrice;
  final double rating;
  final int reviewCount;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final discount = originalPrice > price && originalPrice > 0
        ? ((originalPrice - price) / originalPrice * 100).round()
        : 0;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.05,
                  child: ColoredBox(
                    color: const Color(0xFFF0F2F5),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      semanticLabel: name,
                      errorBuilder: (_, error, stack) => const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 32,
                          color: ShopTheme.muted,
                        ),
                      ),
                    ),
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
                        color: Colors.white,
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
                    style: IconButton.styleFrom(backgroundColor: Colors.white),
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
                      name,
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
                          color: Color(0xFF986515),
                        ),
                        Text(
                          '${rating.toStringAsFixed(1)} ($reviewCount)',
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
                        formatPrice(price),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      originalPrice > price ? formatPrice(originalPrice) : ' ',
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
