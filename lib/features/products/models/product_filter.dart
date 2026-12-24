import 'product.dart';
import 'product_refinement.dart';

class ProductFilter {
  const ProductFilter({
    this.query = '',
    this.categorySlug,
    this.refinement = const ProductRefinement(),
  });

  final String query;
  final String? categorySlug;
  final ProductRefinement refinement;

  bool get isEmpty => this == const ProductFilter();

  /// The API can't search within a category or filter by price.
  bool get needsAllProducts =>
      !refinement.isDefault || (query.isNotEmpty && categorySlug != null);

  List<Product> refine(Iterable<Product> products) {
    final matches = products
        .where(
          (product) =>
              (categorySlug == null || product.category == categorySlug) &&
              refinement.matches(product),
        )
        .toList();
    refinement.applySort(matches);
    return matches;
  }

  /// Searches title and description, same as the API.
  List<Product> applyOffline(Iterable<Product> products) {
    final text = query.toLowerCase();
    return refine(
      products.where(
        (product) =>
            product.title.toLowerCase().contains(text) ||
            product.description.toLowerCase().contains(text),
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ProductFilter &&
      other.query == query &&
      other.categorySlug == categorySlug &&
      other.refinement == refinement;

  @override
  int get hashCode => Object.hash(query, categorySlug, refinement);
}
