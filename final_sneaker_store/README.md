# FINAL Project - Sneaker Store

A complete Flutter e-commerce app that brings together LAB 5-13: a live cloud catalog, global cart and favourites with Provider, GoRouter navigation with deep links, offline persistence, encrypted session storage, and a custom icon and splash screen.

## Screenshots

| Shop | Favourites | Cart | Profile |
| --- | --- | --- | --- |
| <img src="docs/screenshots/shop.png" width="200" alt="Shop"> | <img src="docs/screenshots/favourites.png" width="200" alt="Favourites"> | <img src="docs/screenshots/cart.png" width="200" alt="Cart"> | <img src="docs/screenshots/profile.png" width="200" alt="Profile"> |

Dark mode on a real iPhone 17 (the product screen was opened by the deep link):

| Shop | Product detail |
| --- | --- |
| <img src="docs/screenshots/shop_dark.png" width="200" alt="Shop, dark mode"> | <img src="docs/screenshots/product_dark.png" width="200" alt="Product detail, dark mode"> |

## Run

```sh
cd final_sneaker_store
flutter pub get
flutter run
```

In VS Code open the `final_sneaker_store` folder, choose a device in the status bar and press **F5**.

Deep link test (with the app running from `flutter run`):

```sh
# iOS Simulator
xcrun simctl openurl booted "narxoz://store/product/3"
# Android emulator
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/3"
```

## Screens

| Screen | Route | What it shows |
| --- | --- | --- |
| Shop | `/shop` | Search with debounce, category chips, responsive grid, pull-to-refresh, loading / error / empty states |
| Product detail | `/product/:id` | Hero image, PageView carousel with dots, rating, description, add to cart with quantity, share deep link |
| Favourites | `/favorites` | Saved sneakers, add to cart, remove from favourites |
| Cart | `/cart` | Quantity steppers, swipe to delete with UNDO, total, Clear all, Checkout |
| Profile | `/profile` | Sign in stored in secure storage, dark mode switch, counters |

The four tabs live in a `StatefulShellRoute`, so every tab keeps its own navigation stack. The detail screen is pushed above the bottom bar.

## Dependencies

| Package | Version | Used for |
| --- | --- | --- |
| provider | ^6.1.6 | Global state (`ChangeNotifier`, `context.watch` / `context.read`) |
| go_router | ^18.2.0 | Navigation, tabs, `/product/:id` route |
| http | ^1.7.0 | Loading the catalog over HTTPS |
| shared_preferences | ^2.5.6 | Theme, cart and favourites on disk |
| flutter_secure_storage | ^11.2.0 | Session token in Keychain / KeyStore |
| app_links | ^7.2.2 | Receiving `narxoz://` deep links |
| cupertino_icons | ^1.0.8 | iOS icon font |
| flutter_lints, flutter_test, fake_async | dev | Static analysis and tests |
| flutter_launcher_icons, flutter_native_splash | dev | App icon and splash screen |

## Project structure

```
lib/
  main.dart                 loads SharedPreferences, then runApp()
  app.dart                  MultiProvider, MaterialApp.router, themes, deep link listener
  models/                   Product, CartItem, LoadStatus, UserSession
  providers/                ChangeNotifier stores: Theme, Products, Cart, Favorites, Auth
  services/                 ProductApi (http), LocalStorage (jsonEncode), SecureStore, deep link parser
  router/app_router.dart    GoRouter configuration
  screens/                  Catalog, ProductDetail, Cart, Favorites, Profile, HomeShell
  widgets/                  ProductCard, CartBadgeButton, FavoriteButton, state views, stepper
test/                       34 unit and widget tests
```

## Rubric checklist

| Requirement | Where |
| --- | --- |
| Folders models / providers / screens / widgets | `lib/` |
| Null safety, const constructors | whole project, `flutter analyze` reports no issues |
| 3+ screens with GoRouter | `lib/router/app_router.dart` |
| No RenderFlex overflow | `test/app_flow_test.dart` "no RenderFlex overflow" (320x568, 430x932, 1366x1024, text x1.0 and x1.6) |
| Hero, PageView carousel, Pull-to-Refresh | `widgets/product_card.dart`, `screens/product_detail_screen.dart`, `screens/catalog_screen.dart` |
| Provider + ChangeNotifier store | `lib/providers/`, wired in `lib/app.dart` |
| Multi-screen sync | Add on the detail screen -> badges in the AppBar and bottom bar update (`widgets/cart_badge_button.dart`, `screens/home_shell.dart`) |
| `context.watch` in build, `context.read` in handlers | e.g. `widgets/favorite_button.dart`, `widgets/product_card.dart` |
| Live HTTP to a cloud API | `services/product_api.dart` (GitHub-hosted JSON, 10 s timeout) |
| `Product.fromJson` with `(json['price'] as num).toDouble()` | `models/product.dart` |
| Loading -> Success -> Error + Retry | `providers/products_provider.dart`, `widgets/state_views.dart`; a failed pull-to-refresh keeps the list and shows a SnackBar with Retry |
| Theme pre-loaded before `runApp()` | `main.dart`, `providers/theme_provider.dart` |
| Cart and favourites cached with `jsonEncode` | `services/local_storage.dart` |
| Kill & restart keeps state | `test/providers_test.dart`, `test/app_flow_test.dart` "cart and dark mode survive a restart" |
| Bonus: flutter_secure_storage | `services/secure_store.dart`, Profile sign-in |
| Bonus: deep link `narxoz://store/product/id` | `services/deep_links.dart`, `AndroidManifest.xml`, `ios/Runner/Info.plist` |
| Bonus: search with debounce | `ProductsProvider.search()` (400 ms `Timer`) |
| Bonus: app icon and splash | `assets/branding/`, `flutter_launcher_icons` and `flutter_native_splash` sections in `pubspec.yaml` |

## Kill & restart check

1. Add sneakers to the cart, tap a few hearts and switch to dark mode.
2. Close the app from the app switcher (force quit).
3. Open it again: dark mode is applied from the first frame, and the cart, quantities and favourites are restored, even without internet.

## Error state check

Turn on Airplane mode (on the iOS Simulator, turn off the Mac's network) and start the app or pull to refresh on an empty catalog. The error screen appears with **Retry**; restore the network and tap Retry.

## Regenerate icon and splash

```sh
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Verification

```sh
flutter analyze
flutter test
```

## Notes

- The catalog JSON has one photo per product, so the carousel shows three views of that photo (full view, close-up, detail).
- There is no auth server: sign-in creates a local session token, which is kept only in the Keychain / KeyStore through `flutter_secure_storage`.
- `app_links` registers only when the app is started by Flutter tooling in debug mode. Deep links from outside the app work with `flutter run`, or in profile / release builds.
