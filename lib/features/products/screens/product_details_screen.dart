import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/message_view.dart';
import '../../../core/widgets/saved_data_banner.dart';
import '../../../core/widgets/section.dart';
import '../../cart/widgets/add_to_cart_bar.dart';
import '../../cart/widgets/cart_icon_button.dart';
import '../../favourites/widgets/favourite_button.dart';
import '../models/product.dart';
import '../providers/product_details_provider.dart';
import '../widgets/product_details_skeleton.dart';
import '../widgets/product_gallery.dart';
import '../widgets/product_info_table.dart';
import '../widgets/product_price.dart';
import '../widgets/rating_label.dart';
import '../widgets/review_tile.dart';
import '../widgets/similar_products.dart';
import '../widgets/stock_label.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductDetailsProvider>();
    final product = provider.product;
    final failure = provider.failure;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.detailsTitle),
        actions: [
          if (product != null) FavouriteButton(product: product),
          const CartIconButton(),
          const SizedBox(width: AppDimensions.spaceXs),
        ],
      ),
      bottomNavigationBar: product == null
          ? null
          : AddToCartBar(product: product),
      body: switch (product) {
        final product? => Column(
          children: [
            if (failure != null)
              SavedDataBanner(failure: failure, onRetry: provider.load),
            Expanded(
              child: _ProductDetailsContent(
                product: product,
                similarProducts: provider.similarProducts,
              ),
            ),
          ],
        ),
        null when failure != null => MessageView.error(
          message: failure.message,
          onAction: provider.load,
        ),
        null => const ProductDetailsSkeleton(),
      },
    );
  }
}

class _ProductDetailsContent extends StatelessWidget {
  const _ProductDetailsContent({
    required this.product,
    required this.similarProducts,
  });

  final Product product;
  final List<Product> similarProducts;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProductGallery(
                  images: product.galleryImages,
                  thumbnail: product.thumbnail,
                ),
                Padding(
                  padding: const EdgeInsets.all(AppDimensions.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProductSummary(product: product),
                      Section(
                        title: AppStrings.description,
                        child: _ProductDescription(product: product),
                      ),
                      Section(
                        title: AppStrings.information,
                        child: ProductInfoTable(product: product),
                      ),
                      Section(
                        title: AppStrings.reviews,
                        child: _ProductReviews(product: product),
                      ),
                      if (similarProducts.isNotEmpty)
                        Section(
                          title: AppStrings.similarProducts,
                          child: SimilarProducts(products: similarProducts),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductSummary extends StatelessWidget {
  const _ProductSummary({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final brandAndCategory = [
      ?product.brand,
      Formatters.slugToTitle(product.category),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(brandAndCategory, style: textTheme.bodyMedium),
        const SizedBox(height: AppDimensions.spaceXs),
        Text(product.title, style: textTheme.headlineSmall),
        const SizedBox(height: AppDimensions.spaceSm),
        Wrap(
          spacing: AppDimensions.spaceSm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RatingLabel(rating: product.rating),
            Text(
              AppStrings.reviewCount(product.reviews.length),
              style: textTheme.bodyMedium,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceMd),
        ProductPrice.large(product: product),
        const SizedBox(height: AppDimensions.spaceSm),
        StockLabel(product: product),
      ],
    );
  }
}

class _ProductDescription extends StatelessWidget {
  const _ProductDescription({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(product.description, style: textTheme.bodyLarge),
        if (product.tags.isNotEmpty) ...[
          const SizedBox(height: AppDimensions.spaceSm),
          Text(
            product.tags
                .map((tag) => '#${tag.replaceAll(' ', '-')}')
                .join('  '),
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}

class _ProductReviews extends StatelessWidget {
  const _ProductReviews({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    if (product.reviews.isEmpty) {
      return Text(
        AppStrings.noReviews,
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spaceSm,
      children: [
        for (final review in product.reviews) ReviewTile(review: review),
      ],
    );
  }
}
