import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/toast.dart';
import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final cart = context.read<CartProvider>();
    final isConfirmed = await showConfirmDialog(
      context,
      title: AppStrings.clearCartQuestion,
      message: AppStrings.clearCartMessage,
      confirmLabel: AppStrings.clearCart,
    );
    if (isConfirmed) cart.clear();
  }

  void _remove(BuildContext context, CartItem item) {
    context.read<CartProvider>().remove(item.product);
    showToast(context, AppStrings.removedFromCart(item.product.title));
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cartTitle),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text(AppStrings.clearCart),
            ),
        ],
      ),
      bottomNavigationBar: items.isEmpty ? null : CartSummary(cart: cart),
      body: items.isEmpty
          ? MessageView(
              icon: Icons.shopping_cart_outlined,
              title: AppStrings.emptyCartTitle,
              message: AppStrings.emptyCartMessage,
              actionLabel: AppStrings.browseProducts,
              onAction: () => AppRouter.goToProducts(context),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.contentMaxWidth,
                ),
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  itemCount: items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimensions.spaceMd),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return CartItemTile(
                      key: ValueKey(item.product.id),
                      item: item,
                      onTap: () => AppRouter.openProductDetails(
                        context,
                        item.product.id,
                      ),
                      onIncrease: () => cart.add(item.product),
                      onDecrease: item.quantity == 1
                          ? () => _remove(context, item)
                          : () => cart.removeOne(item.product),
                      onRemove: () => _remove(context, item),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
