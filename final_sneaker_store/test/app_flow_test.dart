import 'dart:async';

import 'package:final_sneaker_store/screens/product_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  Finder navBadge(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  testWidgets('loading spinner, then the product grid', (tester) async {
    await tester.pumpWidget(buildApp(storage: await freshStorage()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Nike Air Everyday'), findsOneWidget);
    expect(find.text('54 990 ₸'), findsOneWidget);
  });

  testWidgets('error state with a working Retry button', (tester) async {
    await tester.pumpWidget(
      buildApp(storage: await freshStorage(), api: scriptedApi([false, true])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Cloud Runner'), findsOneWidget);
  });

  testWidgets('adding on the detail screen updates the tab badge', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(storage: await freshStorage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cloud Runner'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    await tester.tap(find.byTooltip('Increase'));
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(navBadge('2'), findsOneWidget);

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart (2)'), findsOneWidget);
    expect(find.text('95 981 ₸'), findsWidgets);
  });

  testWidgets('favourite heart syncs to the Favourites tab', (tester) async {
    await tester.pumpWidget(buildApp(storage: await freshStorage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favourites').first);
    await tester.pump();
    expect(navBadge('1'), findsOneWidget);
    await tester.tap(find.text('Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('Nike Air Everyday'), findsOneWidget);
  });

  testWidgets('search filters after the debounce', (tester) async {
    await tester.pumpWidget(buildApp(storage: await freshStorage()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'trail');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Cloud Runner'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Cloud Runner'), findsNothing);
    expect(find.text('Forest Trail'), findsOneWidget);
  });

  testWidgets('cart and dark mode survive a restart', (tester) async {
    final storage = await freshStorage();
    await tester.pumpWidget(buildApp(storage: storage));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();

    // "Kill" the app and start a brand-new widget tree on the same disk.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildApp(storage: storage));
    await tester.pump();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(navBadge('1'), findsOneWidget);
  });

  testWidgets('deep link opens the product screen', (tester) async {
    final links = StreamController<Uri>();
    addTearDown(links.close);
    await tester.pumpWidget(
      buildApp(storage: await freshStorage(), deepLinks: links.stream),
    );
    links.add(Uri.parse('narxoz://store/product/3'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    expect(find.text('Trail shoe.'), findsOneWidget);
  });

  testWidgets('profile sign-in is stored and sign-out clears it', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(storage: await freshStorage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Temirlan',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'student@narxoz.kz',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Session token is encrypted'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
  });

  testWidgets('failed pull-to-refresh keeps the list and offers Retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildApp(
        storage: await freshStorage(),
        api: scriptedApi([true, false, true]),
      ),
    );
    await tester.pumpAndSettle();
    await tester.fling(find.byType(GridView), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not refresh'), findsOneWidget);
    expect(find.text('Nike Air Everyday'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
  });

  testWidgets('offline after restart: cart item still opens its detail', (
    tester,
  ) async {
    final storage = await freshStorage();
    await tester.pumpWidget(buildApp(storage: storage));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      buildApp(storage: storage, api: scriptedApi([false])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nike Air Everyday'));
    await tester.pumpAndSettle();
    expect(find.text('Everyday sneaker.'), findsOneWidget);
  });

  group('no RenderFlex overflow', () {
    const sizes = {
      'small phone': Size(320, 568),
      'large phone': Size(430, 932),
      'tablet landscape': Size(1366, 1024),
    };
    for (final entry in sizes.entries) {
      for (final textScale in [1.0, 1.6]) {
        testWidgets('${entry.key} at text x$textScale', (tester) async {
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          await tester.pumpWidget(buildApp(storage: await freshStorage()));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip('Add to cart').first);
          await tester.tap(find.byTooltip('Add to favourites').first);
          await tester.pumpAndSettle();

          // Tap the photo: the "added to cart" SnackBar may cover the title.
          await tester.tap(find.byType(Hero).first);
          await tester.pumpAndSettle();
          expect(find.byType(ProductDetailScreen), findsOneWidget);
          await tester.pageBack();
          await tester.pumpAndSettle();
          for (final tab in ['Favourites', 'Cart', 'Profile', 'Shop']) {
            await tester.tap(find.text(tab).last);
            await tester.pumpAndSettle();
          }
          // Any overflow would have been reported as a test exception.
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
