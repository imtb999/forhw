import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/local_storage.dart';

/// Global cart shared by every screen and saved to disk after each change.
class CartProvider extends ChangeNotifier {
  CartProvider(this._storage) {
    for (final item in _storage.loadCart()) {
      _items[item.product.id] = item;
    }
  }

  final LocalStorage _storage;

  /// Insertion-ordered map: product id -> cart line.
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;

  /// Total number of pairs (shown on the badge).
  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get total =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  bool contains(Product product) => _items.containsKey(product.id);
  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  void add(Product product) {
    final current = _items[product.id];
    _items[product.id] = current == null
        ? CartItem(product: product)
        : current.copyWith(quantity: current.quantity + 1);
    _changed();
  }

  void decrement(Product product) {
    final current = _items[product.id];
    if (current == null) return;
    if (current.quantity <= 1) {
      _items.remove(product.id);
    } else {
      _items[product.id] = current.copyWith(quantity: current.quantity - 1);
    }
    _changed();
  }

  /// Removes the whole line and returns it, so the UI can offer UNDO.
  CartItem? remove(Product product) {
    final removed = _items.remove(product.id);
    if (removed != null) _changed();
    return removed;
  }

  void restore(CartItem item) {
    _items[item.product.id] = item;
    _changed();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _storage.saveCart(items);
  }
}
