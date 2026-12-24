import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../models/product_refinement.dart';
import 'refine_button.dart';

class ListingToolbar extends StatelessWidget {
  const ListingToolbar({
    super.key,
    required this.productCount,
    required this.refinement,
    required this.onRefined,
  });

  final int? productCount;
  final ProductRefinement refinement;
  final ValueChanged<ProductRefinement> onRefined;

  @override
  Widget build(BuildContext context) {
    final count = productCount;
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.spaceLg,
        right: AppDimensions.spaceXs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              count == null ? '' : AppStrings.productCount(count),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Flexible(
            flex: 2,
            child: RefineButton(refinement: refinement, onChanged: onRefined),
          ),
        ],
      ),
    );
  }
}
