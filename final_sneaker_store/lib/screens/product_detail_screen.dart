import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/load_status.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/products_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/rating_badge.dart';
import '../widgets/state_views.dart';

/// Opened by id, so it works from the grid and from a deep link
/// narxoz://store/product/{id} even before the catalog has loaded.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int? productId;

  static String deepLink(Product product) =>
      'narxoz://store/product/${product.id}';

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductsProvider>();
    // Offline after a restart the catalog may be empty, but products in the
    // cart or favourites are saved on disk and can still be shown.
    final product = productId == null
        ? null
        : catalog.byId(productId!) ??
              _savedProduct(
                context.watch<CartProvider>().items.map((i) => i.product),
              ) ??
              _savedProduct(context.watch<FavoritesProvider>().items);

    if (product != null) return _ProductDetailView(product: product);

    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: switch (catalog.status) {
        LoadStatus.loading => const LoadingView(message: 'Loading product...'),
        LoadStatus.error => ErrorView(
          message: catalog.error ?? 'Could not load the product.',
          onRetry: () => context.read<ProductsProvider>().load(),
        ),
        LoadStatus.success => EmptyView(
          icon: Icons.search_off,
          title: 'Product not found',
          message: 'This sneaker is no longer in the catalog.',
          actionLabel: 'Back to shop',
          onAction: () => context.go('/shop'),
        ),
      },
    );
  }

  Product? _savedProduct(Iterable<Product> products) {
    for (final product in products) {
      if (product.id == productId) return product;
    }
    return null;
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView({required this.product});

  final Product product;

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  final PageController _pageController = PageController();
  int _page = 0;

  // The API has one photo per sneaker: the carousel shows it as a full view,
  // a close-up and a detail view.
  static const _views = [
    (label: 'Full view', scale: 1.0, alignment: Alignment.center),
    (label: 'Close-up', scale: 1.6, alignment: Alignment.centerLeft),
    (label: 'Detail', scale: 2.2, alignment: Alignment.centerRight),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          FavoriteButton(product: product),
          IconButton(
            tooltip: 'Share',
            onPressed: () => _share(product),
            icon: const Icon(Icons.share_outlined),
          ),
          const CartBadgeButton(),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Carousel takes ~45% of the height, capped on tablets.
          final carouselHeight = (constraints.maxHeight * 0.45).clamp(
            200.0,
            420.0,
          );
          return ListView(
            children: [
              SizedBox(height: carouselHeight, child: _carousel(product)),
              _dots(theme),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(label: Text(product.category)),
                        RatingBadge(
                          rating: product.rating,
                          reviewCount: product.reviewCount,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(product.title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      product.formattedPrice,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(product.description, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _AddToCartBar(product: product),
    );
  }

  Widget _carousel(Product product) => Hero(
    tag: ProductCard.heroTag(product),
    child: ColoredBox(
      color: Colors.white,
      child: PageView.builder(
        controller: _pageController,
        itemCount: _views.length,
        onPageChanged: (index) => setState(() => _page = index),
        itemBuilder: (_, index) {
          final view = _views[index];
          return ClipRect(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Transform.scale(
                scale: view.scale,
                alignment: view.alignment,
                child: ProductImage(product: product),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _dots(ThemeData theme) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _views.length; i++)
              GestureDetector(
                onTap: () => _pageController.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _page ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${_views[_page].label} · ${_page + 1} / ${_views.length}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    ),
  );

  Future<void> _share(Product product) async {
    final link = ProductDetailScreen.deepLink(product);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Share product',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              SelectableText(link),
              const SizedBox(height: 20),
              FilledButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copy link'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: link));
                  if (!sheetContext.mounted) return;
                  Navigator.pop(sheetContext);
                  if (!mounted) return;
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('Link copied')));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddToCartBar extends StatelessWidget {
  const _AddToCartBar({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final quantity = context.watch<CartProvider>().quantityOf(product);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: quantity == 0
            ? FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => context.read<CartProvider>().add(product),
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Add to cart'),
              )
            : Row(
                children: [
                  QuantityStepper(
                    quantity: quantity,
                    onIncrement: () =>
                        context.read<CartProvider>().add(product),
                    onDecrement: () =>
                        context.read<CartProvider>().decrement(product),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      onPressed: () => context.go('/cart'),
                      icon: const Icon(Icons.shopping_bag),
                      label: const Text(
                        'Go to cart',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
