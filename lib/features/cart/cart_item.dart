class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  final String id;
  final String name;
  final String imageUrl;
  final int price;
  final int quantity;

  int get subtotal => price * quantity;

  CartItem withQuantity(int value) => CartItem(
    id: id,
    name: name,
    imageUrl: imageUrl,
    price: price,
    quantity: value,
  );
}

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
