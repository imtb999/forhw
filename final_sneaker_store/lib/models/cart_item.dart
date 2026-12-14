import 'product.dart';

/// One line of the cart: a product and how many pairs of it.
class CartItem {
  const CartItem({required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'];
    final quantity = json['quantity'];
    return CartItem(
      product: Product.fromJson(
        rawProduct is Map<String, dynamic> ? rawProduct : const {},
      ),
      quantity: quantity is num && quantity >= 1 ? quantity.toInt() : 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'quantity': quantity,
  };
}
