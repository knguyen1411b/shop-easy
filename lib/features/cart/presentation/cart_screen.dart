import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../application/cart_controller.dart';
import '../domain/cart_item.dart';
import '../domain/cart_totals.dart';
import 'widgets/cart_item_tile.dart';
import 'widgets/cart_summary.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    required this.controller,
    this.onContinueShopping,
  });
  final VoidCallback? onContinueShopping;
  final CartController controller;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<CartItem> get _items => widget.controller.items;
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
  }

  @override
  void didUpdateWidget(covariant CartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_refresh);
      widget.controller.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  void _changeQuantity(CartItem item, int quantity) =>
      widget.controller.setQuantity(item.id, quantity);

  Future<bool> _confirmDelete(CartItem item) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.delete_outline, color: ShopTheme.danger),
            title: const Text('Xóa sản phẩm?'),
            content: Text(
              'Bạn có muốn xóa “${item.name}” khỏi giỏ hàng không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Giữ lại'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ShopTheme.danger,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xóa sản phẩm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _removeItem(CartItem item) {
    _changeQuantity(item, 0);
    AppNotice.show(context, Text('Đã xóa ${item.name} khỏi giỏ hàng.'));
  }

  @override
  Widget build(BuildContext context) {
    final totals = widget.controller.totals;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Quay lại',
          onPressed: widget.onContinueShopping ?? () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Mua sắm'),
      ),
      body: SafeArea(
        child: PageWidth(
          maxWidth: 1160,
          child: _items.isEmpty
              ? _emptyCart()
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final items = Column(
                      children: [
                        for (final item in _items)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: ValueKey(item.id),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (_) => _confirmDelete(item),
                              onDismissed: (_) => _removeItem(item),
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 24),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEECEB),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: ShopTheme.danger,
                                ),
                              ),
                              child: CartItemTile(
                                item: item,
                                onQuantityChanged: (value) =>
                                    _changeQuantity(item, value),
                                onDelete: () async {
                                  if (await _confirmDelete(item) && mounted) {
                                    _removeItem(item);
                                  }
                                },
                              ),
                            ),
                          ),
                      ],
                    );
                    final summary = CartSummary(
                      totals: totals,
                      onCheckout: () => AppNotice.show(
                        context,
                        const Text(
                          'Tính năng thanh toán đang được hoàn thiện.',
                        ),
                      ),
                    );
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PageHeading(
                            title: 'Giỏ hàng của bạn',
                            subtitle:
                                '${totals.count} sản phẩm • Kiểm tra trước khi thanh toán',
                          ),
                          ShopSurface(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  color: ShopTheme.primary,
                                  size: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        totals.remainingForFreeShipping > 0
                                            ? 'Thêm ${formatPrice(totals.remainingForFreeShipping)} để miễn phí vận chuyển'
                                            : 'Đơn hàng được miễn phí vận chuyển',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value:
                                              (totals.subtotal /
                                                      CartTotals
                                                          .freeShippingThreshold)
                                                  .clamp(0.0, 1.0),
                                          minHeight: 4,
                                          color: ShopTheme.primary,
                                          backgroundColor: ShopTheme.softBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Vuốt sang trái để xóa sản phẩm',
                            style: TextStyle(
                              fontSize: 12,
                              color: ShopTheme.muted,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (constraints.maxWidth >= 900)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: items),
                                const SizedBox(width: 24),
                                SizedBox(width: 340, child: summary),
                              ],
                            )
                          else ...[
                            items,
                            const SizedBox(height: 12),
                            summary,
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

  Widget _emptyCart() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 56,
            color: ShopTheme.muted,
          ),
          const SizedBox(height: 24),
          Text(
            'Giỏ hàng đang trống',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Thêm sản phẩm bạn yêu thích để bắt đầu.',
            style: TextStyle(color: ShopTheme.muted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed:
                widget.onContinueShopping ?? () => Navigator.pop(context),
            child: const Text('Tiếp tục mua sắm'),
          ),
        ],
      ),
    ),
  );
}
