import 'package:material_ui/material_ui.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_dimensions.dart';
import '../models/product.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    this.onEndReached,
    this.footer,
  });

  static SliverGridDelegate gridDelegate(BuildContext context) =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: AppDimensions.productCardMaxWidth,
        mainAxisExtent: ProductCard.heightFor(context),
        mainAxisSpacing: AppDimensions.spaceMd,
        crossAxisSpacing: AppDimensions.spaceMd,
      );

  static const EdgeInsets padding = EdgeInsets.fromLTRB(
    AppDimensions.spaceLg,
    AppDimensions.spaceXs,
    AppDimensions.spaceLg,
    AppDimensions.spaceLg,
  );

  final List<Product> products;
  final ValueChanged<Product> onProductTap;
  final VoidCallback? onEndReached;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      // Prepares cards and images a bit before they come on screen.
      scrollCacheExtent: const ScrollCacheExtent.pixels(600),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverGrid.builder(
            itemCount: products.length,
            gridDelegate: gridDelegate(context),
            itemBuilder: (context, index) {
              if (onEndReached != null &&
                  index >= products.length - ApiConstants.loadMoreBefore) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) onEndReached?.call();
                });
              }
              final product = products[index];
              return ProductCard(
                key: ValueKey(product.id),
                product: product,
                onTap: () => onProductTap(product),
              );
            },
          ),
        ),
        SliverSafeArea(top: false, sliver: SliverToBoxAdapter(child: footer)),
      ],
    );
  }
}
