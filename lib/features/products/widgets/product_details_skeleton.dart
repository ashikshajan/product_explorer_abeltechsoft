import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/widgets/skeleton.dart';

class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(height: AppDimensions.galleryMaxHeight, radius: 0),
            Padding(
              padding: EdgeInsets.all(AppDimensions.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppDimensions.spaceMd,
                children: [
                  SkeletonBox(width: 120, height: 14),
                  SkeletonBox(width: 240, height: 24),
                  SkeletonBox(width: 100, height: 14),
                  SkeletonBox(width: 160, height: 24),
                  SizedBox(height: AppDimensions.spaceSm),
                  SkeletonBox(height: 14),
                  SkeletonBox(height: 14),
                  SkeletonBox(width: 200, height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
