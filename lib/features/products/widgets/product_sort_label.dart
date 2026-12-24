import '../../../core/constants/app_strings.dart';
import '../models/product_refinement.dart';

extension ProductSortLabel on ProductSort {
  String get label => switch (this) {
    ProductSort.standard => AppStrings.sortStandard,
    ProductSort.priceLowToHigh => AppStrings.sortPriceLowToHigh,
    ProductSort.priceHighToLow => AppStrings.sortPriceHighToLow,
    ProductSort.ratingHighToLow => AppStrings.sortRatingHighToLow,
    ProductSort.ratingLowToHigh => AppStrings.sortRatingLowToHigh,
  };
}
