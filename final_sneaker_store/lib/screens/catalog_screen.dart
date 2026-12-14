import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/load_status.dart';
import '../providers/products_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late final TextEditingController _search = TextEditingController(
    text: context.read<ProductsProvider>().query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ProductsProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sneaker Store'),
        actions: [
          IconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            onPressed: () => context.read<ThemeProvider>().toggle(),
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const CartBadgeButton(),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onChanged: (text) {
                setState(() {}); // shows / hides the clear button
                context.read<ProductsProvider>().search(text);
              },
              decoration: InputDecoration(
                hintText: 'Search sneakers',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                          context.read<ProductsProvider>().clearSearch();
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          if (catalog.status == LoadStatus.success)
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                itemCount: catalog.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = catalog.categories[index];
                  return ChoiceChip(
                    label: Text(category),
                    selected: category == catalog.category,
                    onSelected: (_) => context
                        .read<ProductsProvider>()
                        .selectCategory(category),
                  );
                },
              ),
            ),
          Expanded(child: _buildBody(context, catalog)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductsProvider catalog) {
    switch (catalog.status) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: catalog.error ?? 'Could not load the catalog.',
          onRetry: () => context.read<ProductsProvider>().load(),
        );
      case LoadStatus.success:
        final products = catalog.visible;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: products.isEmpty
              ? const EmptyView(
                  icon: Icons.search_off,
                  title: 'No sneakers found',
                  message: 'Try another search or category.',
                )
              : GridView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  // Column count adapts to the width: 2 on phones, more on
                  // tablets. A fixed tile height keeps every tile in bounds.
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisExtent: _tileHeight(context),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, index) =>
                      ProductCard(product: products[index]),
                ),
        );
    }
  }

  /// Pull-to-refresh keeps the old list on failure and explains why.
  Future<void> _refresh() async {
    final error = await context.read<ProductsProvider>().refresh();
    if (error == null || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Could not refresh: $error'),
          action: SnackBarAction(label: 'Retry', onPressed: _refresh),
        ),
      );
  }

  /// The text part of a tile grows with the system font size.
  double _tileHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return 160 + 76 * scale;
  }
}
