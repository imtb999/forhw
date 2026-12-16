import 'package:flutter/foundation.dart';

import '../models/product.dart';
import '../services/local_storage.dart';

/// Bookmarked sneakers, persisted to disk as JSON.
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._storage)
    : _items = {
        for (final product in _storage.loadFavorites()) product.id: product,
      };

  final LocalStorage _storage;

  /// Replaced with a new map on every change, never mutated in place.
  Map<int, Product> _items;

  List<Product> get items => List.unmodifiable(_items.values);
  int get count => _items.length;
  bool isFavorite(Product product) => _items.containsKey(product.id);

  void toggle(Product product) {
    _items = isFavorite(product)
        ? ({..._items}..remove(product.id))
        : {..._items, product.id: product};
    notifyListeners();
    _storage.saveFavorites(items);
  }
}
