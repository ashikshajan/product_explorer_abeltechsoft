import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/selectable_chip.dart';
import '../../../core/widgets/skeleton.dart';
import '../models/product_category.dart';
import 'category_icons.dart';

class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedSlug,
    required this.isLoading,
    required this.onSelected,
  });

  final List<ProductCategory> categories;
  final String? selectedSlug;
  final bool isLoading;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty && !isLoading) return const SizedBox.shrink();

    final bar = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLg),
      child: Row(
        spacing: AppDimensions.spaceSm,
        children: [
          if (categories.isEmpty)
            for (var i = 0; i < 6; i++)
              const SkeletonBox(
                width: 110,
                height: kMinInteractiveDimension,
                radius: AppDimensions.radiusMd,
              )
          else ...[
            SelectableChip(
              label: AppStrings.allCategories,
              icon: CategoryIcons.all,
              isSelected: selectedSlug == null,
              onTap: () => onSelected(null),
            ),
            for (final category in categories)
              SelectableChip(
                label: category.name,
                icon: CategoryIcons.forSlug(category.slug),
                isSelected: category.slug == selectedSlug,
                onTap: () => onSelected(category.slug),
              ),
          ],
        ],
      ),
    );
    return categories.isEmpty ? Skeleton(child: bar) : bar;
  }
}
