import 'package:material_ui/material_ui.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/skeleton.dart';
import 'product_grid.dart';

class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: ProductGrid.padding,
        gridDelegate: ProductGrid.gridDelegate(context),
        itemCount: ApiConstants.pageSize,
        itemBuilder: (context, index) => const _ProductCardSkeleton(),
      ),
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SkeletonBox(height: AppDimensions.productCardImageHeight, radius: 0),
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(AppDimensions.spaceMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 60, height: 10),
                  SizedBox(height: AppDimensions.spaceSm),
                  SkeletonBox(height: 14),
                  SizedBox(height: AppDimensions.spaceSm),
                  SkeletonBox(width: 90, height: 14),
                  Spacer(),
                  SkeletonBox(width: 80, height: 16),
                  SizedBox(height: AppDimensions.spaceSm),
                  SkeletonBox(width: 44, height: 12),
                  SizedBox(height: AppDimensions.spaceSm),
                  SkeletonBox(
                    height: AppDimensions.cardButtonHeight,
                    radius: AppDimensions.radiusMd,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
