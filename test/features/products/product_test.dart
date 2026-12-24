import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product.dart';

import '../../helpers/fake_api.dart';

void main() {
  test('reads every field and survives a save and restore', () {
    final original = Product.fromJson(productJson(1));
    final restored = Product.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );

    for (final product in [original, restored]) {
      expect(product.title, 'Product 1');
      expect(product.price, 100);
      expect(product.brand, 'Acme');
      expect(product.dimensions?.depth, 3.25);
      expect(product.reviews.single.reviewerName, 'Sam Reviewer');
      expect(
        product.reviews.single.date,
        DateTime.utc(2025, 4, 30, 9, 41, 2, 53),
      );
      expect(product.images, hasLength(2));
      expect(product.minimumOrderQuantity, 2);
    }
    expect(restored.toJson(), original.toJson());
  });

  test('does not store reviewer emails', () {
    final json = jsonEncode(Product.fromJson(productJson(1)).toJson());
    expect(json, isNot(contains('sam@example.com')));
  });

  test('tolerates missing optional fields', () {
    final product = Product.fromJson({'id': 1, 'title': 'Bare'});
    expect(product.brand, isNull);
    expect(product.dimensions, isNull);
    expect(product.reviews, isEmpty);
    expect(product.galleryImages, isEmpty);
    expect(product.hasDiscount, isFalse);
  });

  test('applies the discount to the list price', () {
    const product = Product(
      id: 1,
      title: '',
      price: 200,
      discountPercentage: 12.5,
    );
    expect(product.discountedPrice, 175);
  });

  test('rounds the discounted price to cents', () {
    const product = Product(
      id: 1,
      title: '',
      price: 9.99,
      discountPercentage: 10.48,
    );
    expect(product.discountedPrice, 8.94);
  });

  test('uses the thumbnail when there are no images', () {
    const product = Product(id: 1, title: '', thumbnail: 'thumb');
    expect(product.galleryImages, ['thumb']);
  });

  test('derives the stock level', () {
    Product withStock(int stock, String status) =>
        Product(id: 1, title: '', stock: stock, availabilityStatus: status);
    expect(withStock(9, 'In Stock').stockLevel, StockLevel.inStock);
    expect(withStock(3, 'Low Stock').stockLevel, StockLevel.low);
    expect(withStock(0, 'In Stock').stockLevel, StockLevel.out);
  });
}
