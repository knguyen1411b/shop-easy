import 'cart_item.dart';

class CartTotals {
  CartTotals(Iterable<CartItem> items)
    : subtotal = items.fold(0, (sum, item) => sum + item.subtotal),
      count = items.fold(0, (sum, item) => sum + item.quantity);

  static const freeShippingThreshold = 1000000;
  static const shippingFee = 40000;

  final int subtotal;
  final int count;

  int get shipping =>
      count == 0 || subtotal >= freeShippingThreshold ? 0 : shippingFee;

  int get total => subtotal + shipping;

  int get remainingForFreeShipping =>
      (freeShippingThreshold - subtotal).clamp(0, freeShippingThreshold);

  double get freeShippingProgress =>
      (subtotal / freeShippingThreshold).clamp(0.0, 1.0);
}
