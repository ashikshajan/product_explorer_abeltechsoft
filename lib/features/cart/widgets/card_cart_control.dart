import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/toast.dart';
import '../../products/models/product.dart';
import '../providers/cart_provider.dart';
import 'quantity_stepper.dart';

class CardCartControl extends StatelessWidget {
  const CardCartControl({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final quantity = context.select<CartProvider, int>(
      (cart) => cart.quantityOf(product.id),
    );
    final cart = context.read<CartProvider>();

    if (quantity == 0) {
      final isAvailable = product.stock > 0;
      return FilledButton.tonalIcon(
        style: FilledButton.styleFrom(
          minimumSize: Size.zero,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceSm,
          ),
        ),
        onPressed: isAvailable
            ? () {
                cart.add(product);
                showToast(context, AppStrings.addedToCart(product.title));
              }
            : null,
        icon: isAvailable ? const Icon(Icons.add, size: 18) : null,
        label: FittedBox(
          child: Text(isAvailable ? AppStrings.add : AppStrings.outOfStock),
        ),
      );
    }
    return QuantityStepper(
      isExpanded: true,
      quantity: quantity,
      onDecrease: () {
        cart.removeOne(product);
        if (quantity == 1) {
          showToast(context, AppStrings.removedFromCart(product.title));
        }
      },
      onIncrease: quantity < product.stock ? () => cart.add(product) : null,
    );
  }
}
