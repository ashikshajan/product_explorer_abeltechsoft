import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isSelected
        ? context.colors.onPrimary
        : context.colors.textPrimary;
    return ChoiceChip(
      avatar: icon == null ? null : Icon(icon, color: foreground),
      label: Text(label),
      labelStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: foreground),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      backgroundColor: context.colors.surface,
      selectedColor: context.colors.primary,
      side: BorderSide(
        color: isSelected ? context.colors.primary : context.colors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
    );
  }
}
