import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/local_storage.dart';

/// Global cart shared by every screen and saved to disk after each change.
class CartProvider extends ChangeNotifier {
  CartProvider(this._storage)
    : _items = {for (final item in _storage.loadCart()) item.product.id: item};

  final LocalStorage _storage;

  /// Insertion-ordered map: product id -> cart line.
  ///
  /// Never mutated in place: every change builds a new map, so a widget that
  /// still holds the old one is not changed behind its back, and comparing
  /// old and new state (Selector, BLoC) really sees a difference.
  Map<int, CartItem> _items;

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
    final updated = current == null
        ? CartItem(product: product)
        : current.copyWith(quantity: current.quantity + 1);
    _update({..._items, product.id: updated});
  }

  void decrement(Product product) {
    final current = _items[product.id];
    if (current == null) return;
    if (current.quantity <= 1) {
      remove(product);
    } else {
      final updated = current.copyWith(quantity: current.quantity - 1);
      _update({..._items, product.id: updated});
    }
  }

  /// Removes the whole line and returns it, so the UI can offer UNDO.
  CartItem? remove(Product product) {
    final removed = _items[product.id];
    if (removed != null) _update({..._items}..remove(product.id));
    return removed;
  }

  void restore(CartItem item) => _update({..._items, item.product.id: item});

  void clear() {
    if (_items.isEmpty) return;
    _update({});
  }

  /// The only place that changes the cart: swap, notify, save to disk.
  void _update(Map<int, CartItem> next) {
    _items = next;
    notifyListeners();
    _storage.saveCart(items);
  }
}
