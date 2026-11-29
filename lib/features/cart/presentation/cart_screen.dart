import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';
import 'package:shop_easy/core/widgets/app_notice.dart';
import 'package:shop_easy/core/widgets/page_width.dart';
import 'package:shop_easy/core/widgets/shop_state_view.dart';
import 'package:shop_easy/core/widgets/shop_surface.dart';

import '../application/cart_controller.dart';
import '../domain/cart_item.dart';
import '../domain/cart_totals.dart';
import 'widgets/cart_item_tile.dart';
import 'widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.controller,
    this.onContinueShopping,
  });

  final CartController controller;
  final VoidCallback? onContinueShopping;

  void _handleContinue(BuildContext context) {
    final callback = onContinueShopping;
    if (callback != null) {
      callback();
    } else {
      Navigator.pop(context);
    }
  }

  Future<bool> _confirmDelete(BuildContext context, CartItem item) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            icon: const Icon(Icons.delete_outline, color: ShopTheme.danger),
            title: const Text('Xóa sản phẩm?'),
            content: Text(
              'Bạn có muốn xóa “${item.name}” khỏi giỏ hàng không?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Giữ lại'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: ShopTheme.danger,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Xóa sản phẩm'),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _removeItem(BuildContext context, CartItem item) {
    controller.setQuantity(item.id, 0);
    AppNotice.message(context, 'Đã xóa ${item.name} khỏi giỏ hàng.');
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final items = controller.items;
      final totals = controller.totals;
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Quay lại',
            onPressed: () => _handleContinue(context),
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Text('Giỏ hàng'),
        ),
        body: SafeArea(
          child: PageWidth(
            maxWidth: 1160,
            child: items.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(28),
                      child: ShopStateView(
                        icon: Icons.shopping_bag_outlined,
                        iconSize: 56,
                        title: 'Giỏ hàng đang trống',
                        subtitle: 'Thêm sản phẩm bạn yêu thích để bắt đầu.',
                        actionLabel: 'Tiếp tục mua sắm',
                        onAction: () => _handleContinue(context),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final itemsColumn = Column(
                        children: [
                          for (final item in items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) =>
                                    _confirmDelete(context, item),
                                onDismissed: (_) => _removeItem(context, item),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  decoration: BoxDecoration(
                                    color: ShopTheme.dangerSoft,
                                    borderRadius: BorderRadius.circular(
                                      ShopTheme.radius,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: ShopTheme.danger,
                                  ),
                                ),
                                child: CartItemTile(
                                  item: item,
                                  onQuantityChanged: (value) =>
                                      controller.setQuantity(item.id, value),
                                  onDelete: () async {
                                    final confirmed = await _confirmDelete(
                                      context,
                                      item,
                                    );
                                    if (confirmed && context.mounted) {
                                      _removeItem(context, item);
                                    }
                                  },
                                ),
                              ),
                            ),
                        ],
                      );

                      final summary = CartSummary(
                        totals: totals,
                        onCheckout: () => AppNotice.message(
                          context,
                          'Tính năng thanh toán đang được hoàn thiện.',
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
                            _FreeShippingBanner(totals: totals),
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
                                  Expanded(child: itemsColumn),
                                  const SizedBox(width: 24),
                                  SizedBox(width: 340, child: summary),
                                ],
                              )
                            else ...[
                              itemsColumn,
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
    },
  );
}

class _FreeShippingBanner extends StatelessWidget {
  const _FreeShippingBanner({required this.totals});

  final CartTotals totals;

  @override
  Widget build(BuildContext context) => ShopSurface(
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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                  value: totals.freeShippingProgress,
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
  );
}
