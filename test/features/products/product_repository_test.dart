import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/core/network/api_exception.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product_filter.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product_refinement.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;

  setUp(() {
    resetStorage();
    api = FakeApi(productCount: 45);
  });

  Matcher failsWith(ApiErrorType type) =>
      throwsA(isA<ApiException>().having((e) => e.type, 'type', type));

  Future<List<int>> savedIds() async => [
    for (final product in await createCache().readProducts()) product.id,
  ];

  group('filters', () {
    setUp(() {
      api.products = [
        productJson(1, title: 'Red Lipstick', category: 'beauty'),
        productJson(2, title: 'Red Phone Case'),
        productJson(3, title: 'Charger'),
      ];
    });

    Future<List<int>> load(ProductFilter filter) async {
      final result = await createRepository(api).getProducts(filter: filter);
      return [for (final product in result.data.products) product.id];
    }

    const search = ProductFilter(query: 'red');
    const category = ProductFilter(categorySlug: 'mobile-accessories');
    const both = ProductFilter(
      query: 'red',
      categorySlug: 'mobile-accessories',
    );

    test('use the matching endpoint', () async {
      expect(await load(search), [1, 2]);
      expect(api.requests.last.path, '/products/search');
      expect(api.requests.last.queryParameters['q'], 'red');

      expect(await load(category), [2, 3]);
      expect(api.requests.last.path, '/products/category/mobile-accessories');
    });

    test('combine search and category across every match', () async {
      expect(await load(both), [2]);
      expect(api.requests.single.queryParameters['limit'], '0');
    });

    test('give the same results from saved products offline', () async {
      await load(const ProductFilter());
      api.isOffline = true;
      expect(await load(search), [1, 2]);
      expect(await load(category), [2, 3]);
      expect(await load(both), [2]);
      expect(await load(const ProductFilter(query: 'nothing')), isEmpty);
    });

    test('save results without disturbing the catalogue order', () async {
      await load(const ProductFilter(query: 'charger'));
      expect(await savedIds(), [3]);
      await load(const ProductFilter());
      await load(search);
      expect(await savedIds(), [1, 2, 3]);
    });
  });

  group('sort and price range', () {
    setUp(() {
      // Discounted prices are 10% lower: 90, 45, 270 and 45.
      api.products = [
        productJson(1, price: 100, rating: 3),
        productJson(2, price: 50, rating: 5, category: 'beauty'),
        productJson(3, price: 300, rating: 4),
        productJson(4, price: 50, rating: 1),
      ];
    });

    Future<List<int>> load(
      ProductRefinement refinement, {
      String? category,
    }) async {
      final result = await createRepository(api).getProducts(
        filter: ProductFilter(categorySlug: category, refinement: refinement),
      );
      return [for (final product in result.data.products) product.id];
    }

    Future<void> expectAll() async {
      const sorted = {
        ProductSort.priceLowToHigh: [2, 4, 1, 3],
        ProductSort.priceHighToLow: [3, 1, 2, 4],
        ProductSort.ratingHighToLow: [2, 3, 1, 4],
        ProductSort.ratingLowToHigh: [4, 1, 3, 2],
      };
      for (final MapEntry(key: sort, value: ids) in sorted.entries) {
        expect(await load(ProductRefinement(sort: sort)), ids, reason: '$sort');
      }
      expect(await load(const ProductRefinement(minPrice: 90)), [1, 3]);
      expect(await load(const ProductRefinement(maxPrice: 90)), [1, 2, 4]);
      expect(
        await load(
          const ProductRefinement(
            sort: ProductSort.priceHighToLow,
            minPrice: 45,
            maxPrice: 100,
          ),
          category: 'mobile-accessories',
        ),
        [1, 4],
      );
    }

    test('cover the whole catalogue', () async {
      await expectAll();
      expect(api.requests.first.queryParameters['limit'], '0');
    });

    test('work the same offline', () async {
      await load(const ProductRefinement());
      api.isOffline = true;
      await expectAll();
    });
  });

  test('categories stay available offline', () async {
    final online = await createRepository(api).getCategories();
    api.isOffline = true;
    final offline = await createRepository(api).getCategories();
    expect(online.map((category) => category.slug), [
      'beauty',
      'mobile-accessories',
    ]);
    expect(offline.last.name, online.last.name);
  });

  test('categories are empty when unavailable', () async {
    api.isOffline = true;
    expect(await createRepository(api).getCategories(), isEmpty);
  });

  test('requests pages with limit and skip', () async {
    final result = await createRepository(api).getProducts(skip: 20);
    expect(api.requests.single.queryParameters, {'limit': '20', 'skip': '20'});
    expect(result.failure, isNull);
    expect(result.data.products.first.id, 21);
    expect(result.data.total, 45);
  });

  test('returns every saved page after an offline restart', () async {
    final online = createRepository(api);
    await online.getProducts();
    await online.getProducts(skip: 20);

    api.isOffline = true;
    final result = await createRepository(api).getProducts();

    expect(result.failure?.type, ApiErrorType.noConnection);
    expect(result.data.products.map((product) => product.id), [
      for (var id = 1; id <= 40; id++) id,
    ]);
    expect(result.data.total, 40);
  });

  test('refreshing page one keeps later saved pages in order', () async {
    final repository = createRepository(api);
    await repository.getProducts();
    await repository.getProducts(skip: 20);
    await repository.getProducts();
    expect(await savedIds(), [for (var id = 1; id <= 40; id++) id]);
  });

  test('drops saved products beyond the current total', () async {
    final repository = createRepository(api);
    await repository.getProducts();
    api.products = api.products.take(2).toList();
    await repository.getProducts();
    expect(await savedIds(), [1, 2]);
  });

  test('skips an unreadable saved product', () async {
    hideLogs();
    await createRepository(api).getProducts();
    await SharedPreferencesAsync().setString('products.item.2', '{broken');
    expect(await savedIds(), isNot(contains(2)));
    expect(await savedIds(), hasLength(19));
  });

  test('fails when offline with nothing saved', () async {
    api.isOffline = true;
    final repository = createRepository(api);
    await expectLater(
      repository.getProducts(),
      failsWith(ApiErrorType.noConnection),
    );
    await expectLater(
      repository.getProduct(1),
      failsWith(ApiErrorType.noConnection),
    );
  });

  test(
    'opens a product saved by the listing after an offline restart',
    () async {
      await createRepository(api).getProducts();
      api.isOffline = true;
      final result = await createRepository(api).getProduct(3);
      expect(result.data.title, 'Product 3');
      expect(result.failure?.type, ApiErrorType.noConnection);
    },
  );

  test('does not show a saved copy of a removed product', () async {
    final repository = createRepository(api);
    await repository.getProducts();
    api.products = [];
    await expectLater(
      repository.getProduct(1),
      failsWith(ApiErrorType.notFound),
    );
  });
}
