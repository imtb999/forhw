import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/favorites_provider.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<FavoritesProvider>().isFavorite(product);
    return IconButton(
      tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
      // read: an event handler only sends a command, it must not subscribe.
      onPressed: () => context.read<FavoritesProvider>().toggle(product),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.redAccent : null,
      ),
    );
  }
}
