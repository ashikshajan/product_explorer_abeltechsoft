import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/product_filter.dart';
import '../models/product_refinement.dart';
import '../models/products_page.dart';
import '../services/product_repository.dart';
import 'load_status.dart';

class ProductListProvider extends ChangeNotifier {
  ProductListProvider({required this._repository});

  static const Duration searchDelay = Duration(milliseconds: 400);

  final ProductRepository _repository;

  LoadStatus _status = LoadStatus.loading;
  List<Product> _products = const [];
  ApiException? _failure;
  ApiException? _loadMoreFailure;
  bool _isLoadingMore = false;
  bool _hasMore = false;
  int _nextSkip = 0;
  int _totalCount = 0;

  String _searchText = '';
  Timer? _searchTimer;
  ProductFilter _filter = const ProductFilter();

  List<ProductCategory> _categories = const [];
  bool _isLoadingCategories = false;

  /// Used to ignore responses of older requests.
  int _requestId = 0;
  bool _isDisposed = false;

  LoadStatus get status => _status;
  List<Product> get products => _products;
  int? get totalCount => _status == LoadStatus.success ? _totalCount : null;
  ApiException? get failure => _failure;
  ApiException? get loadMoreFailure => _loadMoreFailure;
  bool get isLoadingMore => _isLoadingMore;
  String get searchText => _searchText;
  String? get selectedCategory => _filter.categorySlug;
  ProductRefinement get refinement => _filter.refinement;
  bool get isFiltered => !_filter.isEmpty;
  List<ProductCategory> get categories => _categories;
  bool get isLoadingCategories => _isLoadingCategories;

  Future<void> load() => _load(useLoaded: false);

  Future<void> _load({required bool useLoaded}) async {
    final requestId = ++_requestId;
    _isLoadingMore = false;
    _loadMoreFailure = null;
    if (_products.isEmpty) {
      _status = LoadStatus.loading;
      _failure = null;
    }
    notifyListeners();
    if (_categories.isEmpty) unawaited(_loadCategories());

    try {
      final result = await _repository.getProducts(
        filter: _filter,
        useLoaded: useLoaded,
      );
      if (_isOutdated(requestId)) return;
      _products = const [];
      _append(result.data);
      _failure = result.failure;
      _status = _products.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } on ApiException catch (error) {
      if (_isOutdated(requestId)) return;
      _failure = error;
      if (_products.isEmpty) _status = LoadStatus.error;
    }
    notifyListeners();
  }

  void updateSearch(String text) {
    _searchText = text;
    _searchTimer?.cancel();
    if (text.trim().isEmpty) {
      submitSearch();
    } else {
      _searchTimer = Timer(searchDelay, submitSearch);
    }
    notifyListeners();
  }

  Future<void> submitSearch() =>
      _applyFilter(selectedCategory, _filter.refinement);

  Future<void> selectCategory(String? slug) =>
      _applyFilter(slug, _filter.refinement);

  Future<void> refine(ProductRefinement refinement) =>
      _applyFilter(selectedCategory, refinement);

  Future<void> clearFilters() {
    _searchText = '';
    return _applyFilter(null, const ProductRefinement());
  }

  Future<void> _applyFilter(
    String? categorySlug,
    ProductRefinement refinement,
  ) async {
    _searchTimer?.cancel();
    final filter = ProductFilter(
      query: _searchText.trim(),
      categorySlug: categorySlug,
      refinement: refinement,
    );
    if (filter == _filter) return;
    _filter = filter;
    _products = const [];
    await _load(useLoaded: true);
  }

  Future<void> _loadCategories() async {
    if (_isLoadingCategories) return;
    _isLoadingCategories = true;
    notifyListeners();
    final categories = await _repository.getCategories();
    if (_isDisposed) return;
    _categories = List.unmodifiable(categories);
    _isLoadingCategories = false;
    notifyListeners();
  }

  /// After an error it waits for the user to tap retry.
  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore || _loadMoreFailure != null) return;
    final requestId = _requestId;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _repository.getProducts(
        skip: _nextSkip,
        filter: _filter,
      );
      if (_isOutdated(requestId)) return;
      _append(result.data);
    } on ApiException catch (error) {
      if (_isOutdated(requestId)) return;
      _loadMoreFailure = error;
    }
    _isLoadingMore = false;
    notifyListeners();
  }

  Future<void> retryLoadMore() {
    _loadMoreFailure = null;
    return loadMore();
  }

  void _append(ProductsPage page) {
    final knownIds = {for (final product in _products) product.id};
    _products = List.unmodifiable([
      ..._products,
      ...page.products.where((product) => !knownIds.contains(product.id)),
    ]);
    _nextSkip = page.skip + page.products.length;
    _totalCount = page.total;
    _hasMore = page.products.isNotEmpty && _nextSkip < page.total;
  }

  bool _isOutdated(int requestId) => _isDisposed || requestId != _requestId;

  @override
  void dispose() {
    _isDisposed = true;
    _searchTimer?.cancel();
    super.dispose();
  }
}
