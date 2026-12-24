import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/formatters.dart';

class PriceField extends StatelessWidget {
  const PriceField({
    super.key,
    required this.label,
    required this.controller,
    required this.validator,
    required this.action,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String text) validator;
  final TextInputAction action;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: action,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
      validator: (value) => validator(value ?? ''),
      decoration: InputDecoration(
        labelText: label,
        prefixText: '${Formatters.currencySymbol} ',
        errorMaxLines: 2,
        contentPadding: const EdgeInsets.all(AppDimensions.spaceMd),
      ),
    );
  }
}
