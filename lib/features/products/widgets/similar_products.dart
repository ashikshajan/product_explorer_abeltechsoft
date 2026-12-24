import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/routing/app_router.dart';
import '../models/product.dart';
import 'product_card.dart';

class SimilarProducts extends StatelessWidget {
  const SimilarProducts({super.key, required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductCard.heightFor(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: products.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: AppDimensions.spaceMd),
        itemBuilder: (context, index) {
          final product = products[index];
          return SizedBox(
            width: AppDimensions.similarProductWidth,
            child: ProductCard(
              product: product,
              onTap: () => AppRouter.openProductDetails(context, product.id),
            ),
          );
        },
      ),
    );
  }
}
