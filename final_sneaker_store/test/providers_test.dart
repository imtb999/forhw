import 'package:fake_async/fake_async.dart';
import 'package:final_sneaker_store/models/load_status.dart';
import 'package:final_sneaker_store/models/product.dart';
import 'package:final_sneaker_store/providers/cart_provider.dart';
import 'package:final_sneaker_store/providers/favorites_provider.dart';
import 'package:final_sneaker_store/providers/products_provider.dart';
import 'package:final_sneaker_store/providers/theme_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final airMax = Product.fromJson(sampleJson[0]);
  final runner = Product.fromJson(sampleJson[1]);

  group('CartProvider', () {
    test('counts pairs and totals by quantity', () async {
      final cart = CartProvider(await freshStorage());
      cart
        ..add(airMax)
        ..add(airMax)
        ..add(runner);
      expect(cart.count, 3);
      expect(cart.total, airMax.price * 2 + runner.price);
      cart.decrement(airMax);
      expect(cart.quantityOf(airMax), 1);
      cart.decrement(airMax);
      expect(cart.contains(airMax), isFalse);
    });

    test('remove returns the line so it can be restored (UNDO)', () async {
      final cart = CartProvider(await freshStorage())
        ..add(airMax)
        ..add(airMax);
      final removed = cart.remove(airMax)!;
      expect(cart.isEmpty, isTrue);
      cart.restore(removed);
      expect(cart.quantityOf(airMax), 2);
    });

    test('kill & restart: a new provider reads the saved cart', () async {
      final storage = await freshStorage();
      CartProvider(storage)
        ..add(airMax)
        ..add(runner)
        ..add(runner);
      await Future<void>.delayed(Duration.zero);

      final restarted = CartProvider(storage);
      expect(restarted.count, 3);
      expect(restarted.quantityOf(runner), 2);
      expect(restarted.items.first.product.title, 'Nike Air Everyday');
    });

    test('corrupted cart JSON does not crash the cold start', () async {
      final storage = await freshStorage({'cart_items': '{not json'});
      expect(CartProvider(storage).isEmpty, isTrue);
    });
  });

  test('FavoritesProvider toggles and persists', () async {
    final storage = await freshStorage();
    FavoritesProvider(storage)
      ..toggle(airMax)
      ..toggle(runner)
      ..toggle(airMax);
    await Future<void>.delayed(Duration.zero);
    final restarted = FavoritesProvider(storage);
    expect(restarted.count, 1);
    expect(restarted.isFavorite(runner), isTrue);
  });

  test('ThemeProvider pre-loads the saved mode', () async {
    final storage = await freshStorage({'dark_mode': true});
    final theme = ThemeProvider(storage);
    expect(theme.isDark, isTrue);
    await theme.toggle();
    expect(storage.isDarkMode, isFalse);
  });

  group('ProductsProvider', () {
    test('loading -> error -> retry -> success', () async {
      final provider = ProductsProvider(scriptedApi([false, true]));
      expect(provider.status, LoadStatus.loading);
      await provider.load();
      expect(provider.status, LoadStatus.error);
      expect(provider.error, contains('503'));
      await provider.load();
      expect(provider.status, LoadStatus.success);
      expect(provider.all, hasLength(3));
      expect(provider.categories, ['All', 'Lifestyle', 'Running', 'Trail']);
    });

    test('a failed refresh keeps the loaded catalog', () async {
      final provider = ProductsProvider(scriptedApi([true, false]));
      await provider.load();
      await provider.refresh();
      expect(provider.status, LoadStatus.success);
      expect(provider.all, hasLength(3));
    });

    test('search is debounced', () async {
      final provider = ProductsProvider(scriptedApi([true]));
      await provider.load();
      fakeAsync((async) {
        provider
          ..search('c')
          ..search('cl')
          ..search('cloud');
        async.elapse(const Duration(milliseconds: 399));
        expect(provider.visible, hasLength(3), reason: 'not applied yet');
        async.elapse(const Duration(milliseconds: 1));
        expect(provider.visible.single.title, 'Cloud Runner');
      });
    });

    test('category filter combines with search', () async {
      final provider = ProductsProvider(
        scriptedApi([true]),
        searchDebounce: Duration.zero,
      );
      await provider.load();
      provider.selectCategory('Trail');
      expect(provider.visible.single.title, 'Forest Trail');
    });
  });
}
