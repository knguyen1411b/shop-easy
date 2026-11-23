import 'package:flutter/material.dart';

import '../../domain/product.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.isFavorite,
    required this.onOpen,
    required this.onFavorite,
    required this.onAddToCart,
  });
  final List<Product> products;
  final bool Function(String) isFavorite;
  final ValueChanged<Product> onOpen, onAddToCart;
  final ValueChanged<String> onFavorite;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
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
          return ProductCard(
            key: ValueKey(product.id),
            onTap: () => onOpen(product),
            name: product.name,
            imageUrl: product.imageUrl,
            price: product.price,
            originalPrice: product.originalPrice,
            rating: product.rating,
            reviewCount: product.reviewCount,
            isFavorite: isFavorite(product.id),
            onFavorite: () => onFavorite(product.id),
            onAddToCart: () {
              onAddToCart(product);
            },
          );
        },
      );
    },
  );
}
