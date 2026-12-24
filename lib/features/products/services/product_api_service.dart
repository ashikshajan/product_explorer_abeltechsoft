import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/product_filter.dart';
import '../models/products_page.dart';

/// https://dummyjson.com/docs/products
class ProductApiService {
  const ProductApiService(this._client);

  final ApiClient _client;

  Future<ProductsPage> fetchProducts({
    required int skip,
    ProductFilter filter = const ProductFilter(),
  }) => _fetchPage(filter, skip: skip, limit: ApiConstants.pageSize);

  Future<List<Product>> fetchAllProducts(ProductFilter filter) async {
    final page = await _fetchPage(filter, skip: 0, limit: ApiConstants.noLimit);
    return page.products;
  }

  Future<Product> fetchProduct(int id) =>
      _client.get(ApiConstants.productById(id), parser: Product.fromJson);

  Future<List<ProductCategory>> fetchCategories() => _client.getList(
    ApiConstants.categories,
    itemParser: ProductCategory.fromJson,
  );

  Future<ProductsPage> _fetchPage(
    ProductFilter filter, {
    required int skip,
    required int limit,
  }) {
    final isSearch = filter.query.isNotEmpty;
    final category = filter.categorySlug;

    var path = ApiConstants.products;
    if (isSearch) {
      path = ApiConstants.searchProducts;
    } else if (category != null) {
      path = ApiConstants.productsByCategory(category);
    }

    return _client.get(
      path,
      queryParameters: {
        ApiConstants.limit: limit,
        ApiConstants.skip: skip,
        if (isSearch) ApiConstants.searchQuery: filter.query,
      },
      parser: ProductsPage.fromJson,
    );
  }
}
