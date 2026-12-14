import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/cart_screen.dart';
import '../screens/catalog_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_shell.dart';
import '../screens/product_detail_screen.dart';
import '../screens/profile_screen.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter createRouter({String initialLocation = '/shop'}) => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute(
      builder: (_, _, shell) => HomeShell(navigationShell: shell),
      // Like StatefulShellRoute.indexedStack, but hidden tabs also get
      // HeroMode(enabled: false): a Hero must fly only from the visible tab.
      navigatorContainerBuilder: (_, shell, children) => IndexedStack(
        index: shell.currentIndex,
        children: [
          for (var i = 0; i < children.length; i++)
            HeroMode(
              enabled: i == shell.currentIndex,
              child: TickerMode(
                enabled: i == shell.currentIndex,
                child: children[i],
              ),
            ),
        ],
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/shop', builder: (_, _) => const CatalogScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (_, _) => const FavoritesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    // Full-screen detail above the bottom bar. Also the deep link target.
    GoRoute(
      path: '/product/:id',
      parentNavigatorKey: _rootKey,
      builder: (_, state) => ProductDetailScreen(
        productId: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
  redirect: (_, state) => state.uri.path == '/' ? '/shop' : null,
);
