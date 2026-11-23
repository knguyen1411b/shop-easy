import 'package:flutter/foundation.dart';

import '../../catalog/domain/product.dart';
import '../domain/cart_item.dart';
import '../domain/cart_totals.dart';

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
