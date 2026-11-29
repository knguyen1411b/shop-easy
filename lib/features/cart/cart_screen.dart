import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/shop_theme.dart';
import '../../core/shop_widgets.dart';
import 'cart_controller.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.controller,
    this.onContinueShopping,
  });

  final CartController controller;
  final VoidCallback? onContinueShopping;

  void _back(BuildContext context) {
    if (onContinueShopping != null) {
      onContinueShopping!();
    } else {
      Navigator.pop(context);
    }
  }

  Future<bool> _confirmDelete(BuildContext context, CartItem item) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.delete_outline, color: ShopTheme.danger),
          title: const Text('Xóa sản phẩm?'),
          content: Text('Bạn có muốn xóa “${item.name}” khỏi giỏ hàng không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Giữ lại'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ShopTheme.danger),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Xóa sản phẩm'),
            ),
          ],
        ),
      ) ??
      false;

  void _remove(BuildContext context, CartItem item) {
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
            onPressed: () => _back(context),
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
                        onAction: () => _back(context),
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final list = Column(
                        children: [
                          for (final item in items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Dismissible(
                                key: ValueKey(item.id),
                                direction: DismissDirection.endToStart,
                                confirmDismiss: (_) =>
                                    _confirmDelete(context, item),
                                onDismissed: (_) => _remove(context, item),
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
                                child: _CartItemTile(
                                  item: item,
                                  onQuantityChanged: (v) =>
                                      controller.setQuantity(item.id, v),
                                  onDelete: () async {
                                    if (await _confirmDelete(context, item) &&
                                        context.mounted) {
                                      _remove(context, item);
                                    }
                                  },
                                ),
                              ),
                            ),
                        ],
                      );

                      final summary = _CartSummary(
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
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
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
                                  Expanded(child: list),
                                  const SizedBox(width: 24),
                                  SizedBox(width: 340, child: summary),
                                ],
                              )
                            else ...[
                              list,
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

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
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
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(color: ShopTheme.border),
                      borderRadius: BorderRadius.circular(
                        ShopTheme.controlRadius,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Giảm số lượng ${item.name}',
                          onPressed: item.quantity > 1
                              ? () => onQuantityChanged(item.quantity - 1)
                              : null,
                          icon: const Icon(Icons.remove, size: 16),
                        ),
                        Text(
                          '${item.quantity}',
                          semanticsLabel:
                              'Số lượng ${item.name}: ${item.quantity}',
                        ),
                        IconButton(
                          tooltip: 'Tăng số lượng ${item.name}',
                          onPressed: () => onQuantityChanged(item.quantity + 1),
                          icon: const Icon(Icons.add, size: 16),
                        ),
                      ],
                    ),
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

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.totals, required this.onCheckout});

  final CartTotals totals;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final threshold = formatPrice(CartTotals.freeShippingThreshold);
    final fee = formatPrice(CartTotals.shippingFee);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ShopTheme.softBlue,
        borderRadius: BorderRadius.circular(ShopTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chi tiết thanh toán',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          _row('Tạm tính', formatPrice(totals.subtotal), 'cart-subtotal'),
          const SizedBox(height: 14),
          _row(
            'Phí vận chuyển',
            totals.shipping == 0 ? 'Miễn phí' : formatPrice(totals.shipping),
            'cart-shipping',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          _row(
            'Tổng cộng',
            formatPrice(totals.total),
            'cart-total',
            isTotal: true,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCheckout,
            icon: const Icon(Icons.lock_outline, size: 20),
            label: const Text(
              'Thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Miễn phí vận chuyển cho đơn từ $threshold.\n'
            'Đơn dưới $threshold: phí vận chuyển $fee.',
            style: const TextStyle(
              fontSize: 12,
              height: 1.6,
              color: ShopTheme.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, String key, {bool isTotal = false}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTotal ? 17 : 14,
                fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
                color: ShopTheme.muted,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              key: ValueKey(key),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isTotal ? 20 : 14,
                fontWeight: FontWeight.w600,
                color: ShopTheme.ink,
              ),
            ),
          ),
        ],
      );
}
