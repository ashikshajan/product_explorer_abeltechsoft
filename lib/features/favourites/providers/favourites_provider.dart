import '../../../core/services/owned_list_provider.dart';
import '../../products/models/product.dart';

class FavouritesProvider extends OwnedListProvider<Product> {
  FavouritesProvider({required super.storage});

  bool contains(int productId) =>
      items.any((product) => product.id == productId);

  bool toggle(Product product) {
    final others = items.where((item) => item.id != product.id).toList();
    final isAdded = others.length == items.length;
    update([if (isAdded) product, ...others]);
    return isAdded;
  }

  @override
  List<Product> merge(List<Product> first, List<Product> second) {
    final knownIds = {for (final product in second) product.id};
    return [
      ...second,
      ...first.where((product) => !knownIds.contains(product.id)),
    ];
  }
}
