import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer_abeltechsoft/core/services/owned_list_provider.dart';
import 'package:product_explorer_abeltechsoft/features/cart/providers/cart_provider.dart';
import 'package:product_explorer_abeltechsoft/features/products/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/test_setup.dart';

void main() {
  // List price 100, 10% off.
  final first = Product.fromJson(productJson(1, stock: 3));
  final second = Product.fromJson(productJson(2));
  final user = OwnedListProvider.userOwner('test-user');

  setUp(resetStorage);

  Future<CartProvider> openCart(String owner) async {
    final cart = createCart();
    await cart.setOwner(owner);
    return cart;
  }

  Map<int, int> quantities(CartProvider cart) => {
    for (final item in cart.items) item.product.id: item.quantity,
  };

  test('adds units and calculates the totals', () async {
    final cart = await openCart(OwnedListProvider.guestOwner);
    cart
      ..add(first)
      ..add(first)
      ..add(second);
    expect(quantities(cart), {1: 2, 2: 1});
    expect(cart.count, 3);
    expect(cart.subtotal, 300);
    expect(cart.savings, 30);
    expect(cart.total, 270);
  });

  test('never goes above the stock', () async {
    final cart = await openCart(OwnedListProvider.guestOwner);
    for (var i = 0; i < 5; i++) {
      cart.add(first);
    }
    expect(quantities(cart), {1: 3});
    cart.add(Product.fromJson(productJson(9, stock: 0)));
    expect(quantities(cart), {1: 3});
  });

  test('removes a product with its last unit', () async {
    final cart = await openCart(OwnedListProvider.guestOwner);
    cart
      ..add(first)
      ..removeOne(first);
    expect(cart.items, isEmpty);
  });

  test('is still there after a restart', () async {
    final cart = await openCart(user);
    cart
      ..add(first)
      ..add(first)
      ..add(second);
    await pumpEventQueue();
    final reopened = await openCart(user);
    expect(quantities(reopened), {1: 2, 2: 1});
    expect(reopened.items.first.product.title, 'Product 1');
  });

  test('keeps the carts of different users apart', () async {
    final cart = await openCart(user);
    cart.add(first);
    await cart.setOwner(null);
    expect(cart.items, isEmpty);
    await cart.setOwner(OwnedListProvider.userOwner('someone-else'));
    expect(cart.items, isEmpty);
    await cart.setOwner(user);
    expect(quantities(cart), {1: 1});
  });

  test('moves the guest cart to the user who signs in', () async {
    final cart = await openCart(user);
    cart
      ..add(first)
      ..add(first);
    await cart.setOwner(OwnedListProvider.guestOwner);
    cart
      ..add(first)
      ..add(first)
      ..add(second);
    await cart.setOwner(user);
    // 2 + 2 units, limited to the stock of 3.
    expect(quantities(cart), {1: 3, 2: 1});
    await cart.setOwner(OwnedListProvider.guestOwner);
    expect(cart.items, isEmpty);
  });

  test('keeps a product that is added while the cart loads', () async {
    (await openCart(user)).add(first);
    await pumpEventQueue();
    final cart = createCart();
    final loading = cart.setOwner(user);
    cart.add(second);
    await loading;
    await pumpEventQueue();
    expect(quantities(cart), {1: 1, 2: 1});
    expect(quantities(await openCart(user)), {1: 1, 2: 1});
  });

  test('skips an unreadable item', () async {
    hideLogs();
    final cart = await openCart(user);
    cart.add(first);
    await pumpEventQueue();
    final preferences = SharedPreferencesAsync();
    final saved = (await preferences.getString('cart.$user'))!;
    await preferences.setString(
      'cart.$user',
      saved.replaceFirst('[', '[{"quantity":1},'),
    );
    expect(quantities(await openCart(user)), {1: 1});
  });
}
