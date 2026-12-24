import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../products/widgets/product_price.dart';
import '../models/cart_item.dart';
import 'quantity_stepper.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDecrease,
    required this.onIncrease,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onTap;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final product = item.product;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppDimensions.spaceMd,
                children: [
                  Container(
                    width: AppDimensions.cartImageSize,
                    height: AppDimensions.cartImageSize,
                    padding: const EdgeInsets.all(AppDimensions.spaceXs),
                    decoration: BoxDecoration(
                      color: AppColors.imageBackground,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSm,
                      ),
                    ),
                    child: AppNetworkImage(url: product.thumbnail),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppDimensions.spaceXs,
                      children: [
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium,
                        ),
                        ProductPrice(product: product),
                        if (item.isBelowMinimumOrder)
                          Text(
                            AppStrings.minimumOrderHint(
                              product.minimumOrderQuantity!,
                            ),
                            style: textTheme.bodySmall?.copyWith(
                              color: context.colors.warning,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: AppStrings.removeFromCart,
                    visualDensity: VisualDensity.compact,
                    onPressed: onRemove,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              Row(
                spacing: AppDimensions.spaceSm,
                children: [
                  QuantityStepper(
                    quantity: item.quantity,
                    onDecrease: onDecrease,
                    onIncrease: item.canAddMore ? onIncrease : null,
                  ),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        Formatters.price(item.total),
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
