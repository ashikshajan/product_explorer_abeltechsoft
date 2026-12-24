import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:product_explorer_abeltechsoft/core/constants/app_strings.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_card.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_details_skeleton.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_grid.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/product_grid_skeleton.dart';
import 'package:product_explorer_abeltechsoft/features/products/widgets/refine_button.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;

  setUp(() {
    resetStorage();
    api = FakeApi();
  });

  group('Product listing', () {
    testWidgets('shows a skeleton, then the product fields', (tester) async {
      final gate = Completer<void>();
      api.gate = gate.future;
      await pumpApp(tester, api);
      await pumpPastSplash(tester);
      expect(find.byType(ProductGridSkeleton), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ProductGridSkeleton), findsNothing);
      final card = find.widgetWithText(ProductCard, 'Product 1');
      for (final text in ['Mobile Accessories', '₹90.00', '₹100.00', '4.3']) {
        expect(
          find.descendant(of: card, matching: find.text(text)),
          findsOneWidget,
        );
      }
    });

    testWidgets('shows an empty state that can be retried', (tester) async {
      api.products = [];
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.emptyTitle), findsOneWidget);

      api.products = [productJson(1)];
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();
      expect(find.text('Product 1'), findsOneWidget);
    });

    testWidgets('shows an error state that can be retried', (tester) async {
      api.errorStatus = 500;
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.serverError), findsOneWidget);

      api.errorStatus = null;
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();
      expect(find.text('Product 1'), findsOneWidget);
    });

    testWidgets('loads more products while scrolling', (tester) async {
      api = FakeApi(productCount: 60);
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      // The second page is loaded ahead.
      expect(api.requests, hasLength(2));

      await tester.scrollUntilVisible(
        find.text('Product 60'),
        400,
        scrollable: find.descendant(
          of: find.byType(ProductGrid),
          matching: find.byType(Scrollable),
        ),
      );
      expect(api.requests, hasLength(3));
    });

    testWidgets('scrolls the last product above the nav bar', (tester) async {
      api = FakeApi(productCount: 12);
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      await tester.fling(
        find.byType(ProductGrid),
        const Offset(0, -3000),
        8000,
      );
      await tester.pumpAndSettle();
      final lastCard = find.widgetWithText(ProductCard, 'Product 12');
      expect(
        tester.getRect(lastCard).bottom,
        lessThan(tester.getRect(find.byType(NavigationBar)).top),
      );
    });

    testWidgets('fills a tablet screen without scrolling', (tester) async {
      api = FakeApi(productCount: 60);
      await pumpApp(tester, api, size: const Size(1032, 1376));
      await tester.pumpAndSettle();
      expect(api.requests.length, greaterThan(1));
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, api, size: const Size(320, 568));
      await tester.pumpAndSettle();
      // Overflow throws and fails the test.
      expect(find.text('Product 1'), findsOneWidget);
      await tester.tap(find.text('Product 1'));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.detailsTitle), findsOneWidget);
    });
  });

  group('Search and filter', () {
    setUp(() {
      api.products = [
        productJson(1, title: 'Red Lipstick', category: 'beauty'),
        productJson(2, title: 'Red Phone Case'),
        productJson(3, title: 'Charger'),
      ];
    });

    Finder chip(String label) => find.widgetWithText(ChoiceChip, label);

    testWidgets('searches once after typing stops', (tester) async {
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      for (final text in ['c', 'ch', 'charger']) {
        await tester.enterText(find.byType(TextField), text);
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(api.requests, hasLength(1));

      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(api.requests, hasLength(2));
      expect(find.byType(ProductCard), findsOneWidget);

      await tester.tap(find.byTooltip(AppStrings.clearSearch));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));
    });

    testWidgets('filters by category with a skeleton', (tester) async {
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: chip('Beauty'),
          matching: find.byIcon(Icons.brush_outlined),
        ),
        findsOneWidget,
      );

      final gate = Completer<void>();
      api.gate = gate.future;
      await tester.tap(chip('Beauty'));
      await tester.pump();
      expect(find.byType(ProductGridSkeleton), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Red Lipstick'), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);

      await tester.tap(chip(AppStrings.allCategories));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));
    });

    testWidgets('keeps the sort button at the right edge', (tester) async {
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      final button = find.ancestor(
        of: find.text(AppStrings.sortAndFilter),
        matching: find.bySubtype<TextButton>(),
      );
      // 390 wide with 4 padding
      expect(tester.getRect(button).right, 386);
    });

    testWidgets('sorts and limits the price in the sheet', (tester) async {
      api.products = [
        productJson(1, title: 'Medium', price: 200),
        productJson(2, title: 'Cheap'),
        productJson(3, title: 'Expensive', price: 1000),
      ];
      await pumpApp(tester, api);
      await tester.pumpAndSettle();

      Future<void> openSheet() async {
        await tester.tap(find.byType(RefineButton));
        await tester.pumpAndSettle();
      }

      Future<void> apply() async {
        await tester.tap(find.text(AppStrings.apply));
        await tester.pumpAndSettle();
      }

      Finder field(String label) => find.widgetWithText(TextFormField, label);
      List<String> titles() => [
        for (final card in tester.widgetList<ProductCard>(
          find.byType(ProductCard),
        ))
          card.product.title,
      ];

      await openSheet();
      expect(tab(AppStrings.homeTab).hitTestable(), findsNothing);
      await tester.tap(chip(AppStrings.sortPriceHighToLow));
      await tester.enterText(field(AppStrings.minimumPrice), '500');
      await tester.enterText(field(AppStrings.maximumPrice), '100');
      await apply();
      expect(find.text(AppStrings.invalidPriceRange), findsOneWidget);

      await tester.enterText(field(AppStrings.minimumPrice), '');
      await tester.enterText(field(AppStrings.maximumPrice), '500');
      await apply();
      expect(titles(), ['Medium', 'Cheap']);
      expect(find.text(AppStrings.productCount(2)), findsOneWidget);
      expect(find.text(AppStrings.sortPriceHighToLow), findsOneWidget);

      await openSheet();
      expect(find.text('500'), findsOneWidget);
      await tester.tap(find.text(AppStrings.reset));
      await tester.pumpAndSettle();
      expect(titles(), ['Medium', 'Cheap', 'Expensive']);
    });

    testWidgets('the sheet fits a small phone with large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, api, size: const Size(320, 568));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(RefineButton));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.sortBy), findsOneWidget);
    });

    testWidgets('offers to clear filters without matches', (tester) async {
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      await tester.tap(chip('Beauty'));
      await tester.enterText(find.byType(TextField), 'charger');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.noMatchesTitle), findsOneWidget);

      await tester.tap(find.text(AppStrings.clearFilters));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));
      expect(find.text('charger'), findsNothing);
    });
  });

  group('Product details', () {
    testWidgets('shows a skeleton when opened directly', (tester) async {
      final gate = Completer<void>();
      api.gate = gate.future;
      await pumpApp(tester, api, initialLocation: '/products/1');
      await pumpPastSplash(tester);
      expect(find.byType(ProductDetailsSkeleton), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Product 1'), findsOneWidget);
    });

    testWidgets('opens from the listing and goes back', (tester) async {
      api.products = [
        productJson(1, category: 'beauty'),
        productJson(2),
        productJson(3, category: 'beauty'),
      ];
      await pumpApp(tester, api);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Product 2'));
      await tester.pumpAndSettle();

      for (final text in [
        'Product 2',
        'Acme · Mobile Accessories',
        'Description of product 2',
        '₹90.00',
        '10% off',
        'In Stock · 7 available',
        'SKU-2',
        '1.5 × 2 × 3.25',
        '30 days return policy',
        'Great!',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsNWidgets(3));
    });

    testWidgets('shows similar products and opens them', (tester) async {
      api.products = [
        productJson(1),
        productJson(2),
        productJson(3, category: 'beauty'),
      ];
      await pumpApp(tester, api, initialLocation: '/products/1');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.similarProducts), findsOneWidget);
      expect(find.byType(ProductCard), findsOneWidget);
      expect(find.text('Product 3'), findsNothing);

      await tester.ensureVisible(find.text('Product 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Product 2'));
      await tester.pumpAndSettle();
      expect(find.text('Description of product 2'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Description of product 1'), findsOneWidget);
    });

    testWidgets('hides similar products when there are none', (tester) async {
      api.products = [productJson(1)];
      await pumpApp(tester, api, initialLocation: '/products/1');
      await tester.pumpAndSettle();
      expect(find.text('Description of product 1'), findsOneWidget);
      expect(find.text(AppStrings.similarProducts), findsNothing);
    });

    testWidgets('switches gallery image with a thumbnail', (tester) async {
      await pumpApp(tester, api, initialLocation: '/products/1');
      await tester.pumpAndSettle();
      PageView gallery() => tester.widget(find.byType(PageView));
      expect(gallery().controller?.page, 0);

      await tester.tap(find.bySemanticsLabel('Product image 2 of 2'));
      await tester.pumpAndSettle();
      expect(gallery().controller?.page, 1);
    });

    testWidgets('shows an error that can be retried', (tester) async {
      api.isOffline = true;
      await pumpApp(tester, api, initialLocation: '/products/1');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.noConnection), findsOneWidget);

      api.isOffline = false;
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();
      expect(find.text('Product 1'), findsOneWidget);
    });

    testWidgets('handles a malformed product link', (tester) async {
      await pumpApp(tester, api, initialLocation: '/products/abc');
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.pageNotFound), findsOneWidget);

      await tester.tap(find.text(AppStrings.backToProducts));
      await tester.pumpAndSettle();
      expect(find.byType(ProductCard), findsWidgets);
    });
  });

  testWidgets('saved products stay available offline', (tester) async {
    // Real async work doesn't run in the fake clock.
    await tester.runAsync(() => createRepository(api).getProducts());
    api.isOffline = true;

    await pumpApp(tester, api);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.offlineBanner), findsOneWidget);

    await tester.tap(find.text('Product 1'));
    await tester.pumpAndSettle();
    expect(find.text('Description of product 1'), findsOneWidget);
    expect(find.text(AppStrings.offlineBanner), findsOneWidget);
  });
}
