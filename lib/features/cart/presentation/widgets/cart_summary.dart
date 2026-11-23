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
  static const _blue = Color(0xFF3755D9);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: ShopTheme.softBlue,
      borderRadius: BorderRadius.circular(20),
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
        _summaryRow(
          'Tạm tính',
          formatPrice(totals.subtotal),
          valueKey: 'cart-subtotal',
        ),
        const SizedBox(height: 14),
        _summaryRow(
          'Phí vận chuyển',
          totals.shipping == 0 ? 'Miễn phí' : formatPrice(totals.shipping),
          valueKey: 'cart-shipping',
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Divider(height: 1),
        ),
        _summaryRow(
          'Tổng cộng',
          formatPrice(totals.total),
          valueKey: 'cart-total',
          total: true,
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onCheckout,
          style: FilledButton.styleFrom(
            backgroundColor: _blue,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(46),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.lock_outline, size: 20),
          label: const Text(
            'Thanh toán',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Miễn phí vận chuyển cho đơn từ 1.000.000 đ.\nĐơn dưới 1.000.000 đ: phí vận chuyển 40.000 đ.',
          style: TextStyle(fontSize: 12, height: 1.6, color: Color(0xFF5D6983)),
        ),
      ],
    ),
  );
  Widget _summaryRow(
    String label,
    String value, {
    required String valueKey,
    bool total = false,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            fontSize: total ? 17 : 14,
            fontWeight: total ? FontWeight.w600 : FontWeight.w400,
            color: const Color(0xFF475569),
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
            fontSize: total ? 20 : 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1B294B),
          ),
        ),
      ),
    ],
  );
}
