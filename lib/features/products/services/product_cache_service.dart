import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../models/products_page.dart';

class ProductCacheService {
  const ProductCacheService(this._preferences);

  static const String _orderKey = 'products.order';
  static const String _categoriesKey = 'products.categories';
  static String _productKey(int id) => 'products.item.$id';

  final SharedPreferencesAsync _preferences;

  Future<void> savePage(ProductsPage page) => _guard(() async {
    await Future.wait(page.products.map(_writeProduct));

    final pageIds = [for (final product in page.products) '${product.id}'];
    final order = await _preferences.getStringList(_orderKey) ?? [];
    final merged = order.where((id) => !pageIds.contains(id)).toList();
    merged.insertAll(page.skip.clamp(0, merged.length), pageIds);
    await _preferences.setStringList(
      _orderKey,
      merged.take(page.total).toList(),
    );
  });

  Future<void> saveFiltered(List<Product> products) => _guard(() async {
    await Future.wait(products.map(_writeProduct));
    final order = await _preferences.getStringList(_orderKey) ?? [];
    final known = order.toSet();
    await _preferences.setStringList(_orderKey, [
      ...order,
      for (final product in products)
        if (!known.contains('${product.id}')) '${product.id}',
    ]);
  });

  Future<void> saveCategories(List<ProductCategory> categories) => _guard(
    () => _preferences.setString(
      _categoriesKey,
      jsonEncode([for (final category in categories) category.toJson()]),
    ),
  );

  Future<List<ProductCategory>> readCategories() async {
    final categories = await _guard(() async {
      final source = await _preferences.getString(_categoriesKey);
      if (source == null) return null;
      return [
        for (final category in jsonDecode(source) as List)
          ProductCategory.fromJson(category as JsonMap),
      ];
    });
    return categories ?? [];
  }

  Future<void> saveProduct(Product product) =>
      _guard(() => _writeProduct(product));

  Future<List<Product>> readProducts() async {
    final products = await _guard(() async {
      final order = await _preferences.getStringList(_orderKey) ?? [];
      if (order.isEmpty) return <Product>[];
      final keys = [for (final id in order) _productKey(int.parse(id))];
      final entries = await _preferences.getAll(allowList: keys.toSet());
      return [for (final key in keys) ?_decode(entries[key])];
    });
    return products ?? [];
  }

  Future<Product?> readProduct(int id) => _guard(
    () async => _decode(await _preferences.getString(_productKey(id))),
  );

  Future<void> _writeProduct(Product product) => _preferences.setString(
    _productKey(product.id),
    jsonEncode(product.toJson()),
  );

  Product? _decode(Object? source) {
    if (source is! String) return null;
    try {
      return Product.fromJson(jsonDecode(source) as JsonMap);
    } catch (error) {
      debugPrint('Ignoring unreadable saved product: $error');
      return null;
    }
  }

  Future<T?> _guard<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } catch (error) {
      debugPrint('Product cache unavailable: $error');
      return null;
    }
  }
}
