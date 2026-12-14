import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/load_status.dart';
import '../models/product.dart';
import '../services/product_api.dart';

/// Catalog state: Loading -> Success / Error, plus search and category filter.
class ProductsProvider extends ChangeNotifier {
  ProductsProvider(
    this._api, {
    this.searchDebounce = const Duration(milliseconds: 400),
  });

  static const allCategories = 'All';

  final ProductApi _api;
  final Duration searchDebounce;

  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = const [];
  String? _error;
  String _query = '';
  String _category = allCategories;
  Timer? _debounce;
  bool _disposed = false;
  int _requestId = 0;

  LoadStatus get status => _status;
  String? get error => _error;
  String get query => _query;
  String get category => _category;
  List<Product> get all => _products;

  List<String> get categories => [
    allCategories,
    ...{for (final product in _products) product.category},
  ];

  /// Products after the search text and category chip are applied.
  List<Product> get visible {
    final needle = _query.trim().toLowerCase();
    return _products
        .where((product) {
          final matchesCategory =
              _category == allCategories || product.category == _category;
          final matchesQuery =
              needle.isEmpty ||
              product.title.toLowerCase().contains(needle) ||
              product.category.toLowerCase().contains(needle);
          return matchesCategory && matchesQuery;
        })
        .toList(growable: false);
  }

  Product? byId(int id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// [showSpinner] is false for pull-to-refresh: the old list stays visible
  /// while RefreshIndicator shows its own spinner.
  /// Returns the error message, or null when the request succeeded.
  Future<String?> load({bool showSpinner = true}) async {
    final requestId = ++_requestId;
    if (showSpinner || _products.isEmpty) {
      _status = LoadStatus.loading;
      _error = null;
      _notify();
    }
    try {
      final products = await _api.fetchProducts();
      if (requestId != _requestId) return null;
      _products = products;
      _status = LoadStatus.success;
      _error = null;
      if (!categories.contains(_category)) _category = allCategories;
    } on ProductApiException catch (e) {
      if (requestId != _requestId) return null;
      _error = e.message;
      // A failed refresh keeps showing the already loaded catalog.
      if (_products.isEmpty) _status = LoadStatus.error;
    }
    _notify();
    return _status == LoadStatus.success && _error == null ? null : _error;
  }

  Future<String?> refresh() => load(showSpinner: false);

  /// Called on every keystroke; the list is filtered only after the user
  /// stops typing for [searchDebounce].
  void search(String text) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
      if (text == _query) return;
      _query = text;
      _notify();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    if (_query.isEmpty) return;
    _query = '';
    _notify();
  }

  void selectCategory(String category) {
    if (category == _category) return;
    _category = category;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}
