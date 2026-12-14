import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Everything the app writes to disk with SharedPreferences.
///
/// Lists are stored as JSON strings (jsonEncode / jsonDecode), so the cart and
/// favourites survive a force-quit and work offline.
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _darkModeKey = 'dark_mode';
  static const _cartKey = 'cart_items';
  static const _favoritesKey = 'favorite_products';

  bool? get isDarkMode => _prefs.getBool(_darkModeKey);
  Future<void> saveDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  List<CartItem> loadCart() => _decodeList(_cartKey, CartItem.fromJson);
  Future<void> saveCart(List<CartItem> items) => _prefs.setString(
    _cartKey,
    jsonEncode(items.map((item) => item.toJson()).toList()),
  );

  List<Product> loadFavorites() => _decodeList(_favoritesKey, Product.fromJson);
  Future<void> saveFavorites(List<Product> products) => _prefs.setString(
    _favoritesKey,
    jsonEncode(products.map((product) => product.toJson()).toList()),
  );

  /// A corrupted value is ignored instead of crashing the cold start.
  List<T> _decodeList<T>(String key, T Function(Map<String, dynamic>) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return [];
      return data.whereType<Map<String, dynamic>>().map(parse).toList();
    } on FormatException {
      return [];
    }
  }
}
