import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductApiException implements Exception {
  const ProductApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Loads the sneaker catalog from the cloud over HTTPS.
class ProductApi {
  ProductApi({http.Client? client, this.timeout = const Duration(seconds: 10)})
    : _client = client ?? http.Client();

  /// JSON catalog published in this GitHub repository.
  static const productsUrl =
      'https://raw.githubusercontent.com/imtb999/forhw/main/lab10_cloud_product_explorer/api/products.json';

  final http.Client _client;
  final Duration timeout;

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client
          .get(Uri.parse(productsUrl))
          .timeout(timeout);
      if (response.statusCode != 200) {
        throw ProductApiException(switch (response.statusCode) {
          404 => 'Catalog not found (404).',
          >= 500 => 'Server is unavailable (${response.statusCode}).',
          _ => 'Request failed (${response.statusCode}).',
        });
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! List) throw const FormatException('Expected a list');
      return data
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(growable: false);
    } on TimeoutException {
      throw const ProductApiException(
        'The request timed out. Check your connection.',
      );
    } on http.ClientException {
      throw const ProductApiException(
        'No internet connection. Check your network and try again.',
      );
    } on FormatException {
      throw const ProductApiException('The server sent invalid data.');
    } on ProductApiException {
      rethrow;
    } catch (_) {
      throw const ProductApiException('Could not load the catalog.');
    }
  }

  void dispose() => _client.close();
}
