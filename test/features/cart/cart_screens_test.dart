import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer_abeltechsoft/core/constants/app_strings.dart';
import 'package:product_explorer_abeltechsoft/features/authentication/models/session.dart';
import 'package:product_explorer_abeltechsoft/features/cart/screens/cart_screen.dart';
import 'package:product_explorer_abeltechsoft/features/cart/widgets/cart_item_tile.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_card.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;

  setUp(() {
    resetStorage();
    api = FakeApi();
  });

  Future<void> start(
    WidgetTester tester, {
    String location = '/',
    Size size = const Size(390, 844),
    Session? session = const GuestSession(),
  }) async {
    await pumpApp(
      tester,
      api,
      initialLocation: location,
      size: size,
      session: session,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder onCard(String title, Finder matching) => find.descendant(
    of: find.widgetWithText(ProductCard, title),
    matching: matching,
  );

  Finder quickAdd(String title) => onCard(title, find.text(AppStrings.add));

  testWidgets('adds from the listing and opens the cart', (tester) async {
    await start(tester);
    await tapAndSettle(tester, quickAdd('Product 1'));
    await tapAndSettle(
      tester,
      onCard('Product 1', find.byTooltip(AppStrings.increaseQuantity)),
    );
    expect(find.text(AppStrings.addedToCart('Product 1')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.addedToCart('Product 1')), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(ProductCard), findsWidgets);

    await tapAndSettle(tester, tab(AppStrings.cartTitle));
    expect(find.byType(CartItemTile), findsOneWidget);
    expect(find.text('₹200.00'), findsOneWidget); // Subtotal
    expect(find.text('−₹20.00'), findsOneWidget); // Discount
    expect(find.text('₹180.00'), findsNWidgets(2)); // Item and total
    // 390 wide with 16 padding
    expect(tester.getRect(find.text('₹180.00').last).right, 374);
    expect(tester.getRect(find.text('₹200.00')).right, 374);
  });

  testWidgets('adds from the details and changes the quantity', (tester) async {
    await start(tester, location: '/products/1');
    await tapAndSettle(tester, find.text(AppStrings.addToCart));
    await tapAndSettle(tester, find.byTooltip(AppStrings.increaseQuantity));
    expect(find.bySemanticsLabel(AppStrings.quantity(2)), findsOneWidget);

    await tapAndSettle(tester, find.text(AppStrings.viewCart));
    expect(find.byType(CartScreen), findsOneWidget);
    await tapAndSettle(tester, find.byTooltip(AppStrings.decreaseQuantity));

    await tapAndSettle(tester, find.text('Product 1'));
    expect(find.text(AppStrings.detailsTitle), findsOneWidget);
    expect(find.bySemanticsLabel(AppStrings.quantity(1)), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
  });

  testWidgets('buy button follows the quantity and does nothing', (
    tester,
  ) async {
    api.products = [productJson(1)];
    await start(tester, location: '/products/1');
    await tapAndSettle(tester, find.text(AppStrings.buyAt('₹90.00')));
    expect(find.text(AppStrings.detailsTitle), findsOneWidget);
    expect(find.text(AppStrings.addToCart), findsOneWidget);

    await tapAndSettle(tester, find.text(AppStrings.addToCart));
    await tapAndSettle(tester, find.byTooltip(AppStrings.increaseQuantity));
    expect(find.text(AppStrings.buyAt('₹180.00')), findsOneWidget);
  });

  testWidgets('corrects the quantity on the card', (tester) async {
    await start(tester);
    await tapAndSettle(tester, quickAdd('Product 1'));
    await tapAndSettle(
      tester,
      onCard('Product 1', find.byTooltip(AppStrings.removeFromCart)),
    );
    expect(find.text(AppStrings.removedFromCart('Product 1')), findsOneWidget);
    expect(quickAdd('Product 1'), findsOneWidget);
    expect(find.text(AppStrings.detailsTitle), findsNothing);
  });

  testWidgets('back returns to the home tab first', (tester) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'product 2');
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    await tapAndSettle(tester, tab(AppStrings.cartTitle));
    expect(find.byType(CartScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsNothing);
    expect(find.byType(ProductCard), findsOneWidget);
  });

  testWidgets('does not offer products that are out of stock', (tester) async {
    api.products = [productJson(1, stock: 0)];
    await start(tester);
    expect(quickAdd('Product 1'), findsNothing);
    expect(
      onCard('Product 1', find.text(AppStrings.outOfStock)),
      findsOneWidget,
    );

    await tapAndSettle(tester, find.text('Product 1'));
    expect(find.text(AppStrings.addToCart), findsNothing);
    expect(
      find.widgetWithText(OutlinedButton, AppStrings.outOfStock),
      findsOneWidget,
    );
  });

  testWidgets('removes products and clears after asking', (tester) async {
    await start(tester);
    await tapAndSettle(tester, quickAdd('Product 1'));
    await tapAndSettle(tester, tab(AppStrings.cartTitle));
    await tapAndSettle(tester, find.byIcon(Icons.close));
    expect(find.text(AppStrings.removedFromCart('Product 1')), findsOneWidget);
    await tapAndSettle(tester, find.text(AppStrings.browseProducts));

    await tapAndSettle(tester, quickAdd('Product 1'));
    await tapAndSettle(tester, tab(AppStrings.cartTitle));

    await tapAndSettle(tester, find.text(AppStrings.clearCart));
    await tapAndSettle(tester, find.text(AppStrings.cancel));
    expect(find.byType(CartItemTile), findsOneWidget);
    await tapAndSettle(tester, find.text(AppStrings.clearCart));
    await tapAndSettle(tester, find.text(AppStrings.clearCart).last);
    expect(find.text(AppStrings.emptyCartTitle), findsOneWidget);
  });

  testWidgets('is kept after a restart, even offline', (tester) async {
    await start(tester);
    await tapAndSettle(tester, quickAdd('Product 1'));
    api.isOffline = true;
    await start(tester, session: null, location: '/cart');
    expect(find.byType(CartItemTile), findsOneWidget);

    await tapAndSettle(tester, tab(AppStrings.homeTab));
    expect(find.text(AppStrings.offlineBanner), findsOneWidget);
  });

  testWidgets('a guest keeps the cart when signing in', (tester) async {
    await start(tester);
    await tapAndSettle(tester, quickAdd('Product 1'));
    await tapAndSettle(tester, tab(AppStrings.profileTitle));
    await tapAndSettle(tester, find.text(AppStrings.signIn));
    await tester.enterText(find.byType(TextFormField).first, FakeApi.username);
    await tester.enterText(find.byType(TextFormField).last, FakeApi.password);
    await tapAndSettle(tester, find.text(AppStrings.signIn));
    await tapAndSettle(tester, tab(AppStrings.cartTitle));
    expect(find.byType(CartItemTile), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    api.products = [
      productJson(1, title: 'A product with quite a long name', stock: 99),
      productJson(2, title: 'Another product with quite a long name'),
    ];
    const size = Size(320, 568);
    await start(tester, location: '/products/1', size: size);
    await tapAndSettle(tester, find.text(AppStrings.addToCart));
    for (var i = 0; i < 10; i++) {
      await tapAndSettle(tester, find.byTooltip(AppStrings.increaseQuantity));
    }
    await tapAndSettle(tester, find.byTooltip(AppStrings.cartTitle));
    expect(find.byType(CartItemTile), findsOneWidget);
  });
}
