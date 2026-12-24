import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AppBar;
import 'package:product_explorer_abeltechsoft/core/constants/app_strings.dart';
import 'package:product_explorer_abeltechsoft/core/services/owned_list_provider.dart';
import 'package:product_explorer_abeltechsoft/features/favourites/providers/favourites_provider.dart';
import 'package:product_explorer_abeltechsoft/features/favourites/screens/favourites_screen.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_card.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  setUp(resetStorage);

  group('FavouritesProvider', () {
    Product product(int id) => Product.fromJson(productJson(id));
    final user = OwnedListProvider.userOwner('test-user');

    Future<FavouritesProvider> open(String owner) async {
      final favourites = createFavourites();
      await favourites.setOwner(owner);
      return favourites;
    }

    List<int> ids(FavouritesProvider favourites) => [
      for (final product in favourites.items) product.id,
    ];

    test('toggles, lists the newest first and is saved', () async {
      final favourites = await open(user);
      expect(favourites.toggle(product(1)), isTrue);
      expect(favourites.toggle(product(2)), isTrue);
      expect(favourites.toggle(product(3)), isTrue);
      expect(favourites.toggle(product(2)), isFalse);
      expect(ids(favourites), [3, 1]);
      await pumpEventQueue();
      expect(ids(await open(user)), [3, 1]);
    });

    test('moves guest favourites to the user without duplicates', () async {
      final favourites = await open(user);
      favourites
        ..toggle(product(1))
        ..toggle(product(2));
      await favourites.setOwner(OwnedListProvider.guestOwner);
      expect(ids(favourites), isEmpty);
      favourites
        ..toggle(product(2))
        ..toggle(product(3));
      await favourites.setOwner(user);
      expect(ids(favourites), [3, 2, 1]);
    });
  });

  testWidgets('marks on the listing and details and lists them', (
    tester,
  ) async {
    final api = FakeApi();

    Future<void> tapAndSettle(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await pumpApp(tester, api);
    await tester.pumpAndSettle();
    await tapAndSettle(tab(AppStrings.favouritesTitle));
    expect(find.text(AppStrings.noFavouritesTitle), findsOneWidget);
    await tapAndSettle(find.text(AppStrings.browseProducts));

    await tapAndSettle(
      find.descendant(
        of: find.widgetWithText(ProductCard, 'Product 1'),
        matching: find.byTooltip(AppStrings.addToFavourites),
      ),
    );
    expect(find.text(AppStrings.addedToFavourites), findsOneWidget);
    expect(find.text(AppStrings.productsTitle), findsOneWidget);

    await tapAndSettle(find.text('Product 2'));
    await tapAndSettle(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip(AppStrings.addToFavourites),
      ),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Restart while offline.
    api.isOffline = true;
    await pumpApp(tester, api, session: null);
    await tester.pumpAndSettle();
    await tapAndSettle(tab(AppStrings.favouritesTitle));
    expect(find.byType(FavouritesScreen), findsOneWidget);
    expect(find.byType(ProductCard), findsNWidgets(2));

    await tapAndSettle(find.byTooltip(AppStrings.removeFromFavourites).first);
    expect(find.byType(ProductCard), findsOneWidget);
    expect(find.text('Product 1'), findsOneWidget);

    await tapAndSettle(find.text('Product 1'));
    expect(find.text(AppStrings.detailsTitle), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FavouritesScreen), findsOneWidget);
  });
}
