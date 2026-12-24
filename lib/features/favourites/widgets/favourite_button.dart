import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/toast.dart';
import '../../products/models/product.dart';
import '../providers/favourites_provider.dart';

class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.product})
    : _isOnImage = false;

  const FavouriteButton.onImage({super.key, required this.product})
    : _isOnImage = true;

  final Product product;
  final bool _isOnImage;

  void _toggle(BuildContext context) {
    final isAdded = context.read<FavouritesProvider>().toggle(product);
    showToast(
      context,
      isAdded ? AppStrings.addedToFavourites : AppStrings.removedFromFavourites,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.select<FavouritesProvider, bool>(
      (favourites) => favourites.contains(product.id),
    );
    final colors = _isOnImage ? AppColors.light : context.colors;
    return IconButton(
      onPressed: () => _toggle(context),
      tooltip: isFavourite
          ? AppStrings.removeFromFavourites
          : AppStrings.addToFavourites,
      color: isFavourite ? colors.error : colors.textSecondary,
      icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
    );
  }
}
