import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../providers/cart_provider.dart';
import 'cart_badge.dart';

class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((cart) => cart.count);
    return IconButton(
      icon: CartBadge(
        count: count,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
      tooltip: AppStrings.cartTitle,
      onPressed: () => AppRouter.goToCart(context),
    );
  }
}
