
class CartItem {
  final int productId;
  final String name;
  final int price;
  final int qty;

  const CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
  });

  int get subtotal => price * qty;

  CartItem copyWith({int? qty}) {
    return CartItem(
      productId: productId,
      name: name,
      price: price,
      qty: qty ?? this.qty,
    );
  }

  Map<String, dynamic> toMap(String userId) {
    return {
      'user_id': userId,
      'product_id': productId,
      'name': name,
      'price': price,
      'qty': qty,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['product_id'] as int,
      name: map['name'] as String,
      price: map['price'] as int,
      qty: map['qty'] as int,
    );
  }
}
