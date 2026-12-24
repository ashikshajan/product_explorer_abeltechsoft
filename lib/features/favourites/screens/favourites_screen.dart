import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/widgets/message_view.dart';
import '../../products/widgets/product_grid.dart';
import '../providers/favourites_provider.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<FavouritesProvider>().items;
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favouritesTitle)),
      body: products.isEmpty
          ? MessageView(
              icon: Icons.favorite_border,
              title: AppStrings.noFavouritesTitle,
              message: AppStrings.noFavouritesMessage,
              actionLabel: AppStrings.browseProducts,
              onAction: () => AppRouter.goToProducts(context),
            )
          : ProductGrid(
              products: products,
              onProductTap: (product) =>
                  AppRouter.openProductDetails(context, product.id),
            ),
    );
  }
}
