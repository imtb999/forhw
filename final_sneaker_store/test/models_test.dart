import 'package:final_sneaker_store/models/cart_item.dart';
import 'package:final_sneaker_store/models/product.dart';
import 'package:final_sneaker_store/services/deep_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product.fromJson', () {
    test('converts an int price to double', () {
      final product = Product.fromJson({'id': 1, 'price': 54990});
      expect(product.price, isA<double>());
      expect(product.price, 54990.0);
    });

    test('uses safe defaults for missing or mistyped fields', () {
      final product = Product.fromJson({
        'id': '7',
        'price': 'free',
        'rating': 'n/a',
      });
      expect(product.id, 0);
      expect(product.price, 0.0);
      expect(product.title, 'Untitled');
      expect(product.rating, 0.0);
      expect(product.reviewCount, 0);
    });

    test('toJson round-trips through fromJson', () {
      final original = Product.fromJson({
        'id': 5,
        'title': 'Runner',
        'price': 1500.5,
        'category': 'Running',
        'image': 'https://example.com/a.jpg',
        'rating': {'rate': 4.2, 'count': 9},
      });
      final copy = Product.fromJson(original.toJson());
      expect(copy.title, 'Runner');
      expect(copy.price, 1500.5);
      expect(copy.imageUrl, 'https://example.com/a.jpg');
      expect(copy.reviewCount, 9);
    });

    test('formats tenge with thousands separators', () {
      expect(Product.formatPrice(1234567), '1 234 567 ₸');
      expect(Product.formatPrice(990), '990 ₸');
    });
  });

  test('CartItem keeps quantity through JSON', () {
    final item = CartItem(
      product: Product.fromJson({'id': 2, 'price': 100}),
      quantity: 3,
    );
    final copy = CartItem.fromJson(item.toJson());
    expect(copy.quantity, 3);
    expect(copy.subtotal, 300);
  });

  group('locationForDeepLink', () {
    test('maps product links', () {
      expect(
        locationForDeepLink(Uri.parse('narxoz://store/product/3')),
        '/product/3',
      );
    });

    test('maps the store root and cart', () {
      expect(locationForDeepLink(Uri.parse('narxoz://store')), '/shop');
      expect(locationForDeepLink(Uri.parse('narxoz://store/cart')), '/cart');
    });

    test('rejects unknown links', () {
      expect(locationForDeepLink(Uri.parse('https://store/product/3')), isNull);
      expect(
        locationForDeepLink(Uri.parse('narxoz://store/product/abc')),
        isNull,
      );
      expect(
        locationForDeepLink(Uri.parse('narxoz://other/product/3')),
        isNull,
      );
    });
  });
}
