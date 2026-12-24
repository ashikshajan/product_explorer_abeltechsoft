import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_strings.dart';

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const List<(ThemeMode, IconData, String)> _options = [
    (ThemeMode.system, Icons.brightness_auto_outlined, AppStrings.themeSystem),
    (ThemeMode.light, Icons.light_mode_outlined, AppStrings.themeLight),
    (ThemeMode.dark, Icons.dark_mode_outlined, AppStrings.themeDark),
  ];

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: RadioGroup<ThemeMode>(
        groupValue: selected,
        onChanged: (mode) {
          if (mode != null) onSelected(mode);
        },
        child: Column(
          children: [
            for (final (mode, icon, label) in _options)
              RadioListTile<ThemeMode>(
                value: mode,
                title: Text(label),
                secondary: Icon(icon),
                controlAffinity: ListTileControlAffinity.trailing,
              ),
          ],
        ),
      ),
    );
  }
}
