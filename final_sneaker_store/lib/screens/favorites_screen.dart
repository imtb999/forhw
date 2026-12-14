import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().items;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourites'),
        actions: const [CartBadgeButton()],
      ),
      body: favorites.isEmpty
          ? _empty(context)
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final product = favorites[index];
                return ListTile(
                  onTap: () => context.push('/product/${product.id}'),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ColoredBox(
                      color: Colors.white,
                      child: SizedBox.square(
                        dimension: 56,
                        child: ProductImage(product: product),
                      ),
                    ),
                  ),
                  title: Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(product.formattedPrice),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Add to cart',
                        onPressed: () =>
                            context.read<CartProvider>().add(product),
                        icon: const Icon(Icons.add_shopping_cart),
                      ),
                      FavoriteButton(product: product),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _empty(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No favourites yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the heart on a sneaker to save it here.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.tonal(
            onPressed: () => context.go('/shop'),
            child: const Text('Browse sneakers'),
          ),
        ],
      ),
    ),
  );
}
