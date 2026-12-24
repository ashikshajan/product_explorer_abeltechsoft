import '../../../core/network/api_exception.dart';
import '../models/fetch_result.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/product_filter.dart';
import '../models/products_page.dart';
import 'product_api_service.dart';
import 'product_cache_service.dart';

class ProductRepository {
  ProductRepository({required this._api, required this._cache});

  final ProductApiService _api;
  final ProductCacheService _cache;
  final Map<int, Product> _seen = {};

  List<Product>? _loadedProducts;
  ProductFilter? _loadedFilter;

  Product? peekProduct(int id) => _seen[id];

  Future<FetchResult<ProductsPage>> getProducts({
    int skip = 0,
    ProductFilter filter = const ProductFilter(),
    bool useLoaded = false,
  }) async {
    try {
      if (filter.needsAllProducts) {
        return FetchResult.fresh(
          await _getRefined(filter, useLoaded: useLoaded),
        );
      }
      final page = await _api.fetchProducts(skip: skip, filter: filter);
      _remember(page.products);
      if (filter.isEmpty) {
        await _cache.savePage(page);
      } else {
        await _cache.saveFiltered(page.products);
      }
      return FetchResult.fresh(page);
    } on ApiException catch (failure) {
      if (skip > 0) rethrow;
      final saved = await _cache.readProducts();
      if (saved.isEmpty) rethrow;
      _remember(saved);
      final matches = filter.applyOffline(saved);
      return FetchResult.saved(
        ProductsPage(products: matches, total: matches.length, skip: 0),
        failure,
      );
    }
  }

  Future<ProductsPage> _getRefined(
    ProductFilter filter, {
    required bool useLoaded,
  }) async {
    final baseFilter = ProductFilter(
      query: filter.query,
      categorySlug: filter.categorySlug,
    );
    var products = _loadedProducts;
    if (products == null || !useLoaded || baseFilter != _loadedFilter) {
      products = await _api.fetchAllProducts(filter);
      _loadedProducts = products;
      _loadedFilter = baseFilter;
      _remember(products);
      await _cache.saveFiltered(products);
    }
    final matches = filter.refine(products);
    return ProductsPage(products: matches, total: matches.length, skip: 0);
  }

  Future<List<ProductCategory>> getCategories() async {
    try {
      final categories = await _api.fetchCategories();
      await _cache.saveCategories(categories);
      return categories;
    } on ApiException {
      return _cache.readCategories();
    }
  }

  Future<FetchResult<Product>> getProduct(int id) async {
    try {
      final product = await _api.fetchProduct(id);
      _remember([product]);
      await _cache.saveProduct(product);
      return FetchResult.fresh(product);
    } on ApiException catch (failure) {
      if (failure.type == ApiErrorType.notFound) rethrow;
      final saved = _seen[id] ?? await _cache.readProduct(id);
      if (saved == null) rethrow;
      return FetchResult.saved(saved, failure);
    }
  }

  void _remember(Iterable<Product> products) {
    for (final product in products) {
      _seen[product.id] = product;
    }
  }
}
