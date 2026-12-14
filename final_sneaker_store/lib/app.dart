import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/products_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'services/deep_links.dart';
import 'services/local_storage.dart';
import 'services/product_api.dart';
import 'services/secure_store.dart';

/// Root widget. All state lives in providers created once here, above the
/// router, so every screen reads the same instances.
class SneakerStoreApp extends StatelessWidget {
  const SneakerStoreApp({
    super.key,
    required this.storage,
    required this.themeProvider,
    required this.api,
    required this.secureStore,
    required this.deepLinks,
    this.searchDebounce = const Duration(milliseconds: 400),
  });

  final LocalStorage storage;
  final ThemeProvider themeProvider;
  final ProductApi api;
  final SecureStore secureStore;
  final Stream<Uri> deepLinks;
  final Duration searchDebounce;

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      // Created in main() before runApp(), so the saved mode is already known.
      ChangeNotifierProvider.value(value: themeProvider),
      ChangeNotifierProvider(
        create: (_) =>
            ProductsProvider(api, searchDebounce: searchDebounce)..load(),
      ),
      ChangeNotifierProvider(create: (_) => CartProvider(storage)),
      ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
      ChangeNotifierProvider(
        create: (_) => AuthProvider(secureStore)..restore(),
      ),
    ],
    child: _RouterApp(deepLinks: deepLinks),
  );
}

class _RouterApp extends StatefulWidget {
  const _RouterApp({required this.deepLinks});

  final Stream<Uri> deepLinks;

  @override
  State<_RouterApp> createState() => _RouterAppState();
}

class _RouterAppState extends State<_RouterApp> {
  final GoRouter _router = createRouter();
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    // Delivers the link that launched the app and every later one.
    _links = widget.deepLinks.listen((uri) {
      final location = locationForDeepLink(uri);
      if (location == null) return;
      if (location.startsWith('/product/')) {
        _router.push(location);
      } else {
        _router.go(location);
      }
    });
  }

  @override
  void dispose() {
    _links?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;
    return MaterialApp.router(
      title: 'Sneaker Store',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }

  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFFE53935),
      brightness: brightness,
    ),
  );
}
