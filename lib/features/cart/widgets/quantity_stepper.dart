import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
    this.isExpanded = false,
  });

  final int quantity;
  final VoidCallback onDecrease;

  /// Null when out of stock.
  final VoidCallback? onIncrease;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final isLast = quantity == 1;
    final decrease = IconButton(
      icon: Icon(isLast ? Icons.delete_outline : Icons.remove),
      tooltip: isLast ? AppStrings.removeFromCart : AppStrings.decreaseQuantity,
      onPressed: onDecrease,
    );
    final increase = IconButton(
      icon: const Icon(Icons.add),
      tooltip: onIncrease == null
          ? AppStrings.allStockInCart
          : AppStrings.increaseQuantity,
      onPressed: onIncrease,
    );
    final label = Semantics(
      label: AppStrings.quantity(quantity),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 24),
        child: Text(
          '$quantity',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.border),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Row(
        mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
        children: isExpanded
            ? [
                Expanded(flex: 3, child: decrease),
                Expanded(
                  flex: 2,
                  child: FittedBox(fit: BoxFit.scaleDown, child: label),
                ),
                Expanded(flex: 3, child: increase),
              ]
            : [decrease, label, increase],
      ),
    );
  }
}
