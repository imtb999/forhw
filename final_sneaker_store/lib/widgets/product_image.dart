import 'package:flutter/material.dart';

import '../models/product.dart';

/// Network photo with a spinner while loading and an icon if it fails.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.contain,
  });

  final Product product;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (product.imageUrl.isEmpty) {
      return const Center(
        child: Icon(Icons.image_not_supported_outlined, size: 40),
      );
    }
    return Image.network(
      product.imageUrl,
      fit: fit,
      errorBuilder: (_, _, _) =>
          const Center(child: Icon(Icons.broken_image_outlined, size: 40)),
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Center(
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
    );
  }
}
