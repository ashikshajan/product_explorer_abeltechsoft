import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../products/models/product.dart';
import '../providers/cart_provider.dart';
import 'bottom_bar.dart';
import 'buy_button.dart';
import 'quantity_stepper.dart';

class AddToCartBar extends StatelessWidget {
  const AddToCartBar({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final quantity = cart.quantityOf(product.id);

    if (quantity == 0) {
      final isAvailable = product.stock > 0;
      return BottomBar(
        child: Row(
          spacing: AppDimensions.spaceMd,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isAvailable ? () => cart.add(product) : null,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isAvailable ? AppStrings.addToCart : AppStrings.outOfStock,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
            Expanded(child: BuyButton(product: product)),
          ],
        ),
      );
    }
    return BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.spaceSm,
        children: [
          Row(
            spacing: AppDimensions.spaceMd,
            children: [
              QuantityStepper(
                quantity: quantity,
                onDecrease: () => cart.removeOne(product),
                onIncrease: quantity < product.stock
                    ? () => cart.add(product)
                    : null,
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => AppRouter.goToCart(context),
                  child: const Text(AppStrings.viewCart),
                ),
              ),
            ],
          ),
          BuyButton(product: product, quantity: quantity),
        ],
      ),
    );
  }
}
