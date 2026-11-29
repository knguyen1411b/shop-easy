import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/shop_network_image.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../../domain/cart_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onDelete,
  });

  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => ShopSurface(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
          child: ShopNetworkImage(
            url: item.imageUrl,
            width: 72,
            height: 88,
            semanticLabel: item.name,
            placeholderColor: ShopTheme.background,
            fallbackIconSize: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              Text(
                formatPrice(item.price),
                style: const TextStyle(color: ShopTheme.muted, fontSize: 12),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _QuantityStepper(
                    itemName: item.name,
                    quantity: item.quantity,
                    onChanged: onQuantityChanged,
                  ),
                  IconButton(
                    tooltip: 'Xóa ${item.name}',
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: ShopTheme.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                formatPrice(item.subtotal),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({
    required this.itemName,
    required this.quantity,
    required this.onChanged,
  });

  final String itemName;
  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: ShopTheme.border),
      borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Giảm số lượng $itemName',
          onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
          icon: const Icon(Icons.remove, size: 16),
        ),
        Text('$quantity', semanticsLabel: 'Số lượng $itemName: $quantity'),
        IconButton(
          tooltip: 'Tăng số lượng $itemName',
          onPressed: () => onChanged(quantity + 1),
          icon: const Icon(Icons.add, size: 16),
        ),
      ],
    ),
  );
}
