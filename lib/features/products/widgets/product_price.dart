import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../models/product.dart';

class ProductPrice extends StatelessWidget {
  const ProductPrice({super.key, required this.product}) : _isLarge = false;

  const ProductPrice.large({super.key, required this.product})
    : _isLarge = true;

  final Product product;
  final bool _isLarge;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final current = Text(
      Formatters.price(product.discountedPrice),
      maxLines: 1,
      style: _isLarge ? textTheme.headlineSmall : textTheme.titleMedium,
    );
    if (!product.hasDiscount) return current;

    final original = Text(
      Formatters.price(product.price),
      maxLines: 1,
      style: (_isLarge ? textTheme.bodyLarge : textTheme.bodySmall)?.copyWith(
        color: context.colors.textSecondary,
        decoration: TextDecoration.lineThrough,
      ),
    );

    if (!_isLarge) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: AppDimensions.spaceXs,
          children: [current, original],
        ),
      );
    }
    return Wrap(
      spacing: AppDimensions.spaceSm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        current,
        original,
        Text(
          AppStrings.percentOff(product.discountPercent),
          style: textTheme.labelLarge?.copyWith(color: context.colors.discount),
        ),
      ],
    );
  }
}
