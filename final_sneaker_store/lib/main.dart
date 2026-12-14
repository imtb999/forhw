import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/theme_provider.dart';
import 'services/local_storage.dart';
import 'services/product_api.dart';
import 'services/secure_store.dart';

Future<void> main() async {
  // Plugins (SharedPreferences) need the binding before runApp().
  WidgetsFlutterBinding.ensureInitialized();
  // Read the saved theme, cart and favourites from disk BEFORE the first
  // frame, so a dark-mode user never sees a light flash on cold start.
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorage(prefs);
  final themeProvider = ThemeProvider(storage); // reads dark_mode from disk

  runApp(
    SneakerStoreApp(
      storage: storage,
      themeProvider: themeProvider,
      api: ProductApi(),
      secureStore: SecureStore(),
      deepLinks: AppLinks().uriLinkStream,
    ),
  );
}
