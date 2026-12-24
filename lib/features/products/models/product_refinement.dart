import 'product.dart';

enum ProductSort {
  standard,
  priceLowToHigh,
  priceHighToLow,
  ratingHighToLow,
  ratingLowToHigh,
}

/// Uses the discounted price, since that's what the user sees.
class ProductRefinement {
  const ProductRefinement({
    this.sort = ProductSort.standard,
    this.minPrice,
    this.maxPrice,
  });

  final ProductSort sort;
  final double? minPrice;
  final double? maxPrice;

  bool get isDefault => this == const ProductRefinement();
  int get activeCount {
    var count = 0;
    if (sort != ProductSort.standard) count++;
    if (minPrice != null || maxPrice != null) count++;
    return count;
  }

  bool matches(Product product) {
    final price = product.discountedPrice;
    if (minPrice != null && price < minPrice!) return false;
    if (maxPrice != null && price > maxPrice!) return false;
    return true;
  }

  int _compare(Product a, Product b) => switch (sort) {
    ProductSort.standard => 0,
    ProductSort.priceLowToHigh => a.discountedPrice.compareTo(
      b.discountedPrice,
    ),
    ProductSort.priceHighToLow => b.discountedPrice.compareTo(
      a.discountedPrice,
    ),
    ProductSort.ratingHighToLow => b.rating.compareTo(a.rating),
    ProductSort.ratingLowToHigh => a.rating.compareTo(b.rating),
  };

  /// Same price or rating falls back to id.
  void applySort(List<Product> products) {
    if (sort == ProductSort.standard) return;
    products.sort((a, b) {
      final result = _compare(a, b);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
  }

  @override
  bool operator ==(Object other) =>
      other is ProductRefinement &&
      other.sort == sort &&
      other.minPrice == minPrice &&
      other.maxPrice == maxPrice;

  @override
  int get hashCode => Object.hash(sort, minPrice, maxPrice);
}
