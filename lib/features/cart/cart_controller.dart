import 'package:flutter/foundation.dart';

import '../catalog/product_service.dart';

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

class CartController extends ChangeNotifier {
  CartController({Iterable<CartItem> items = const []}) {
    for (final item in items) {
      if (item.quantity < 1 || item.price < 0) {
        throw ArgumentError('Invalid cart item');
      }
      _items[item.id] = item;
    }
  }

  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  CartTotals get totals => CartTotals(_items.values);

  void add(Product product) {
    final existing = _items[product.id];
    _items[product.id] = CartItem(
      id: product.id,
      name: product.name,
      imageUrl: product.imageUrl,
      price: product.price,
      quantity: (existing?.quantity ?? 0) + 1,
    );
    notifyListeners();
  }

  void setQuantity(String id, int quantity) {
    if (quantity < 0) throw ArgumentError.value(quantity, 'quantity');
    final item = _items[id];
    if (item == null) return;
    if (quantity == 0) {
      _items.remove(id);
    } else {
      _items[id] = item.withQuantity(quantity);
    }
    notifyListeners();
  }
}
