import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../cart/widgets/card_cart_control.dart';
import '../../favourites/widgets/favourite_button.dart';
import '../models/product.dart';
import 'product_price.dart';
import 'rating_label.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;
  static const double _textHeight = 108;

  static double heightFor(BuildContext context) {
    const smallestFontSize = 12.0;
    final factor =
        MediaQuery.textScalerOf(context).scale(smallestFontSize) /
        smallestFontSize;
    return AppDimensions.productCardImageHeight +
        AppDimensions.spaceMd * 2 +
        _textHeight * factor +
        AppDimensions.cardButtonHeight +
        AppDimensions.spaceSm;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final content = Card(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Ink(
                height: AppDimensions.productCardImageHeight,
                color: AppColors.imageBackground,
                padding: const EdgeInsets.all(AppDimensions.spaceSm),
                child: AppNetworkImage(url: product.thumbnail),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Formatters.slugToTitle(product.category),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall,
                      ),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      const Spacer(),
                      ProductPrice(product: product),
                      RatingLabel(rating: product.rating),
                      const SizedBox(
                        height:
                            AppDimensions.cardButtonHeight +
                            AppDimensions.spaceSm,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        Positioned(
          top: 0,
          right: 0,
          child: FavouriteButton.onImage(product: product),
        ),
        Positioned(
          left: AppDimensions.spaceSm,
          right: AppDimensions.spaceSm,
          bottom: AppDimensions.spaceMd,
          height: AppDimensions.cardButtonHeight,
          child: CardCartControl(product: product),
        ),
      ],
    );
  }
}
