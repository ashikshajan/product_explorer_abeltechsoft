import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/selectable_chip.dart';
import '../models/product_refinement.dart';
import 'price_field.dart';
import 'product_sort_label.dart';

class RefineSheet extends StatefulWidget {
  const RefineSheet({super.key, required this.initial});

  final ProductRefinement initial;

  @override
  State<RefineSheet> createState() => _RefineSheetState();
}

class _RefineSheetState extends State<RefineSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _minimum = TextEditingController(
    text: _format(widget.initial.minPrice),
  );
  late final _maximum = TextEditingController(
    text: _format(widget.initial.maxPrice),
  );
  late ProductSort _sort = widget.initial.sort;

  @override
  void dispose() {
    _minimum.dispose();
    _maximum.dispose();
    super.dispose();
  }

  static String _format(double? value) =>
      value?.toString().replaceFirst(RegExp(r'\.0$'), '') ?? '';

  String? _validateAmount(String text) {
    if (text.isEmpty || double.tryParse(text) != null) return null;
    return AppStrings.invalidAmount;
  }

  String? _validateMaximum(String text) {
    final error = _validateAmount(text);
    if (error != null) return error;
    final minimum = double.tryParse(_minimum.text);
    final maximum = double.tryParse(text);
    if (minimum != null && maximum != null && maximum < minimum) {
      return AppStrings.invalidPriceRange;
    }
    return null;
  }

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ProductRefinement(
        sort: _sort,
        minPrice: double.tryParse(_minimum.text),
        maxPrice: double.tryParse(_maximum.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spaceLg,
          0,
          AppDimensions.spaceLg,
          AppDimensions.spaceLg,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppStrings.sortBy,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              Wrap(
                spacing: AppDimensions.spaceSm,
                children: [
                  for (final sort in ProductSort.values)
                    SelectableChip(
                      label: sort.label,
                      isSelected: sort == _sort,
                      onTap: () => setState(() => _sort = sort),
                    ),
                ],
              ),
              Section(
                title: AppStrings.priceRange,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppDimensions.spaceMd,
                  children: [
                    Expanded(
                      child: PriceField(
                        label: AppStrings.minimumPrice,
                        controller: _minimum,
                        validator: _validateAmount,
                        action: TextInputAction.next,
                      ),
                    ),
                    Expanded(
                      child: PriceField(
                        label: AppStrings.maximumPrice,
                        controller: _maximum,
                        validator: _validateMaximum,
                        action: TextInputAction.done,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXl),
              Row(
                spacing: AppDimensions.spaceMd,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          Navigator.pop(context, const ProductRefinement()),
                      child: const Text(AppStrings.reset),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: _apply,
                      child: const Text(AppStrings.apply),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
