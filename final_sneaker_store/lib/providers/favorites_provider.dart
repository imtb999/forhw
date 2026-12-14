import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/local_storage.dart';

/// Bookmarked sneakers, persisted to disk as JSON.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._storage) {
    for (final product in _storage.loadFavorites()) {
      _items[product.id] = product;
    }
  }

  final LocalStorage _storage;
  final Map<int, Product> _items = {};

  List<Product> get items => List.unmodifiable(_items.values);
  int get count => _items.length;
  bool isFavorite(Product product) => _items.containsKey(product.id);

  void toggle(Product product) {
    if (_items.remove(product.id) == null) _items[product.id] = product;
    notifyListeners();
    _storage.saveFavorites(items);
  }
}
