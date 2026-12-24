import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../models/product.dart';

class StockLabel extends StatelessWidget {
  const StockLabel({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final level = product.stockLevel;
    final (icon, color) = switch (level) {
      StockLevel.inStock => (
        Icons.check_circle_outline,
        context.colors.success,
      ),
      StockLevel.low => (Icons.error_outline, context.colors.warning),
      StockLevel.out => (Icons.cancel_outlined, context.colors.error),
    };
    final text = level == StockLevel.out
        ? AppStrings.outOfStock
        : '${product.availabilityStatus ?? AppStrings.inStock} · '
              '${AppStrings.unitsAvailable(product.stock)}';

    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppDimensions.spaceXs),
        Flexible(
          child: Text(
            text,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
