import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product_refinement.dart';
import 'package:product_explorer_abeltechsoft/features/products/providers/load_status.dart';
import 'package:product_explorer_abeltechsoft/features/products/providers/product_list_provider.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  late FakeApi api;
  late ProductListProvider provider;

  setUp(() {
    resetStorage();
    api = FakeApi(productCount: 45);
    provider = ProductListProvider(repository: createRepository(api));
  });

  test('loads pages until the catalogue ends', () async {
    await provider.load();
    expect(provider.status, LoadStatus.success);
    expect(provider.products, hasLength(20));

    await provider.loadMore();
    await provider.loadMore();
    expect(provider.products, hasLength(45));

    await provider.loadMore();
    expect(api.requests, hasLength(3));
  });

  test('ignores a second loadMore while one is running', () async {
    await provider.load();
    await Future.wait([provider.loadMore(), provider.loadMore()]);
    expect(api.requests, hasLength(2));
    expect(provider.products, hasLength(40));
  });

  test('waits for a retry after a failed page', () async {
    await provider.load();
    api.errorStatus = 500;
    await provider.loadMore();
    expect(provider.loadMoreFailure, isNotNull);
    expect(provider.products, hasLength(20));

    api.errorStatus = null;
    await provider.loadMore();
    expect(provider.products, hasLength(20));

    await provider.retryLoadMore();
    expect(provider.loadMoreFailure, isNull);
    expect(provider.products, hasLength(40));
  });

  test('drops a page that arrives after a refresh', () async {
    await provider.load();
    final gate = Completer<void>();
    api.gate = gate.future;
    final outdatedPage = provider.loadMore();
    await pumpEventQueue();

    api.gate = null;
    await provider.load();
    gate.complete();
    await outdatedPage;

    expect(provider.products, hasLength(20));
    expect(provider.isLoadingMore, isFalse);
  });

  test('keeps products on screen when a refresh fails', () async {
    await provider.load();
    api.isOffline = true;
    await provider.load();
    expect(provider.status, LoadStatus.success);
    expect(provider.products, hasLength(20));
    expect(provider.failure, isNotNull);

    api.isOffline = false;
    await provider.load();
    expect(provider.failure, isNull);
  });

  test('keeps the filter when loading more', () async {
    await provider.load();
    await provider.selectCategory('mobile-accessories');
    await provider.loadMore();
    expect(api.requests.last.path, '/products/category/mobile-accessories');
    expect(api.requests.last.queryParameters['skip'], '20');
    expect(provider.products, hasLength(40));
  });

  test('ignores results of a filter that is no longer selected', () async {
    await provider.load();
    final gate = Completer<void>();
    api.gate = gate.future;
    final outdated = provider.selectCategory('beauty');
    await pumpEventQueue();

    api.gate = null;
    await provider.selectCategory('mobile-accessories');
    gate.complete();
    await outdated;
    expect(provider.selectedCategory, 'mobile-accessories');
    expect(provider.products, hasLength(20));
  });

  test('downloads once for several sort orders, but refreshes', () async {
    await provider.load();
    const byPrice = ProductRefinement(sort: ProductSort.priceLowToHigh);
    await provider.refine(byPrice);
    await provider.refine(const ProductRefinement(minPrice: 5));
    expect(api.requests, hasLength(2));
    expect(provider.products, hasLength(45));

    await provider.load();
    expect(api.requests, hasLength(3));
    await provider.selectCategory('beauty');
    expect(api.requests, hasLength(4));
    expect(provider.status, LoadStatus.empty);
  });

  test('does not reload when the filter is unchanged', () async {
    await provider.load();
    await provider.selectCategory(null);
    await provider.submitSearch();
    expect(api.requests, hasLength(1));
  });

  test('loads categories again after they failed', () async {
    api.isOffline = true;
    await provider.load();
    expect(provider.categories, isEmpty);
    api.isOffline = false;
    await provider.load();
    await pumpEventQueue();
    expect(provider.categories, hasLength(2));
  });

  test('does not notify after being disposed', () async {
    final loading = provider.load();
    provider.dispose();
    await loading;
  });
}
