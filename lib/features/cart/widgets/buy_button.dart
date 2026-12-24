import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../products/models/product.dart';

class BuyButton extends StatelessWidget {
  const BuyButton({super.key, required this.product, this.quantity = 1});

  final Product product;
  final int quantity;

  // There is no checkout yet, so tapping does nothing.
  void _buy() {}

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: product.stock > 0 ? _buy : null,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          AppStrings.buyAt(
            Formatters.price(product.discountedPrice * quantity),
          ),
          maxLines: 1,
        ),
      ),
    );
  }
}
