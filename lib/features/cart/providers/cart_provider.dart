import 'dart:math';

import '../../../core/services/owned_list_provider.dart';
import '../../products/models/product.dart';
import '../models/cart_item.dart';

/// Saved on the device, DummyJSON doesn't really store carts.
class CartProvider extends OwnedListProvider<CartItem> {
  CartProvider({required super.storage});

  int get count => items.fold(0, (sum, item) => sum + item.quantity);

  double get total => items.fold(0, (sum, item) => sum + item.total);
  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.totalBeforeDiscount);
  double get savings => subtotal - total;

  int quantityOf(int productId) {
    for (final item in items) {
      if (item.product.id == productId) return item.quantity;
    }
    return 0;
  }

  void add(Product product) =>
      _setQuantity(product, quantityOf(product.id) + 1);

  void removeOne(Product product) =>
      _setQuantity(product, quantityOf(product.id) - 1);

  void remove(Product product) => _setQuantity(product, 0);

  void clear() => update(const []);

  void _setQuantity(Product product, int requested) {
    final quantity = min(requested, product.stock);
    final index = items.indexWhere((item) => item.product.id == product.id);
    final changed = [...items];
    final isInCart = index >= 0;
    if (quantity > 0) {
      final item = CartItem(product: product, quantity: quantity);
      if (isInCart) {
        changed[index] = item;
      } else {
        changed.add(item);
      }
    } else if (isInCart) {
      changed.removeAt(index);
    }
    update(changed);
  }

  @override
  List<CartItem> merge(List<CartItem> first, List<CartItem> second) {
    final merged = {for (final item in first) item.product.id: item};
    for (final item in second) {
      final existing = merged[item.product.id]?.quantity ?? 0;
      merged[item.product.id] = CartItem(
        product: item.product,
        quantity: min(existing + item.quantity, item.product.stock),
      );
    }
    return merged.values.toList();
  }
}
