import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/product.dart';
import '../models/product_filter.dart';
import '../services/product_repository.dart';
import 'load_status.dart';

class ProductDetailsProvider extends ChangeNotifier {
  ProductDetailsProvider({
    required ProductRepository repository,
    required this.productId,
  }) : _repository = repository,
       _product = repository.peekProduct(productId) {
    if (_product != null) _status = LoadStatus.success;
  }

  static const int _maxSimilarProducts = 10;

  final ProductRepository _repository;
  final int productId;

  LoadStatus _status = LoadStatus.loading;
  Product? _product;
  List<Product> _similarProducts = const [];
  ApiException? _failure;
  bool _isDisposed = false;

  LoadStatus get status => _status;
  Product? get product => _product;
  List<Product> get similarProducts => _similarProducts;
  ApiException? get failure => _failure;

  Future<void> load() async {
    if (_product == null) {
      _status = LoadStatus.loading;
      notifyListeners();
    }

    try {
      final result = await _repository.getProduct(productId);
      _product = result.data;
      _failure = result.failure;
      _status = LoadStatus.success;
    } on ApiException catch (error) {
      _product = null;
      _failure = error;
      _status = LoadStatus.error;
    }
    if (_isDisposed) return;
    notifyListeners();
    await _loadSimilarProducts();
  }

  /// Products of the same category. Left out if they can't be loaded.
  Future<void> _loadSimilarProducts() async {
    final category = _product?.category ?? '';
    if (category.isEmpty) return;
    try {
      final result = await _repository.getProducts(
        filter: ProductFilter(categorySlug: category),
      );
      _similarProducts = result.data.products
          .where((product) => product.id != productId)
          .take(_maxSimilarProducts)
          .toList();
    } on ApiException {
      return;
    }
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
