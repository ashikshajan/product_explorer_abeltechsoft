import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';
import '../models/product_refinement.dart';
import 'product_sort_label.dart';
import 'refine_sheet.dart';

class RefineButton extends StatelessWidget {
  const RefineButton({
    super.key,
    required this.refinement,
    required this.onChanged,
  });

  final ProductRefinement refinement;
  final ValueChanged<ProductRefinement> onChanged;

  Future<void> _open(BuildContext context) async {
    final result = await showModalBottomSheet<ProductRefinement>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => RefineSheet(initial: refinement),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final count = refinement.activeCount;
    return TextButton.icon(
      onPressed: () => _open(context),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.tune),
      ),
      label: Text(
        refinement.sort == ProductSort.standard
            ? AppStrings.sortAndFilter
            : refinement.sort.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
