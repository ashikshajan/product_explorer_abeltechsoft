import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/info_table.dart';
import '../models/product.dart';

class ProductInfoTable extends StatelessWidget {
  const ProductInfoTable({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final dimensions = product.dimensions;
    return InfoTable(
      rows: [
        (AppStrings.brand, product.brand),
        (AppStrings.category, Formatters.slugToTitle(product.category)),
        (AppStrings.sku, product.sku),
        (AppStrings.weight, product.weight?.toString()),
        (
          AppStrings.dimensions,
          dimensions == null
              ? null
              : '${dimensions.width} × ${dimensions.height} × '
                    '${dimensions.depth}',
        ),
        (AppStrings.minimumOrder, product.minimumOrderQuantity?.toString()),
        (AppStrings.shipping, product.shippingInformation),
        (AppStrings.warranty, product.warrantyInformation),
        (AppStrings.returns, product.returnPolicy),
      ],
    );
  }
}
