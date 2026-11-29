import 'package:flutter/material.dart';
import 'package:shop_easy/core/formatters/currency.dart';
import 'package:shop_easy/core/theme/shop_theme.dart';

import '../../domain/cart_totals.dart';

class CartSummary extends StatelessWidget {
  const CartSummary({
    super.key,
    required this.totals,
    required this.onCheckout,
  });

  final CartTotals totals;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final thresholdText = formatPrice(CartTotals.freeShippingThreshold);
    final shippingFeeText = formatPrice(CartTotals.shippingFee);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ShopTheme.softBlue,
        borderRadius: BorderRadius.circular(ShopTheme.radius),
        border: Border.all(color: ShopTheme.softBlue),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Chi tiết thanh toán',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          _SummaryRow(
            label: 'Tạm tính',
            value: formatPrice(totals.subtotal),
            valueKey: 'cart-subtotal',
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Phí vận chuyển',
            value: totals.shipping == 0
                ? 'Miễn phí'
                : formatPrice(totals.shipping),
            valueKey: 'cart-shipping',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: 'Tổng cộng',
            value: formatPrice(totals.total),
            valueKey: 'cart-total',
            isTotal: true,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onCheckout,
            style: FilledButton.styleFrom(
              backgroundColor: ShopTheme.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(ShopTheme.controlRadius),
              ),
            ),
            icon: const Icon(Icons.lock_outline, size: 20),
            label: const Text(
              'Thanh toán',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Miễn phí vận chuyển cho đơn từ $thresholdText.\n'
            'Đơn dưới $thresholdText: phí vận chuyển $shippingFeeText.',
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
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final String valueKey;
  final bool isTotal;

  @override
  Widget build(BuildContext context) => Row(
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
          key: ValueKey(valueKey),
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
