class CartItem {
  const CartItem({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });
  final String id, name, imageUrl;
  final int price, quantity;
  int get subtotal => price * quantity;
  CartItem withQuantity(int value) => CartItem(
    id: id,
    name: name,
    imageUrl: imageUrl,
    price: price,
    quantity: value,
  );
}
