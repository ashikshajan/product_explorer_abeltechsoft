import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../providers/cart_provider.dart';
import 'bottom_bar.dart';

class CartSummary extends StatelessWidget {
  const CartSummary({super.key, required this.cart});

  final CartProvider cart;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimensions.spaceXs,
        children: [
          if (cart.savings > 0) ...[
            _SummaryRow(
              label: AppStrings.subtotal,
              value: Formatters.price(cart.subtotal),
              style: textTheme.bodyMedium,
            ),
            _SummaryRow(
              label: AppStrings.discount,
              value: '−${Formatters.price(cart.savings)}',
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.discount,
              ),
            ),
          ],
          _SummaryRow(
            label: AppStrings.total,
            value: Formatters.price(cart.total),
            style: textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.style,
  });

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: AppDimensions.spaceMd,
      children: [
        Flexible(child: Text(label, style: style)),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(value, style: style),
          ),
        ),
      ],
    );
  }
}
