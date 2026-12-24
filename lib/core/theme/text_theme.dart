import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';

TextTheme buildTextTheme(AppColors colors) {
  final primary = colors.textPrimary;
  final secondary = colors.textSecondary;
  return TextTheme(
    headlineSmall: AppTextStyles.headline.copyWith(color: primary),
    titleLarge: AppTextStyles.title.copyWith(color: primary),
    titleMedium: AppTextStyles.subtitle.copyWith(color: primary),
    bodyLarge: AppTextStyles.body.copyWith(color: primary),
    bodyMedium: AppTextStyles.bodySecondary.copyWith(color: secondary),
    bodySmall: AppTextStyles.caption.copyWith(color: secondary),
    labelLarge: AppTextStyles.label.copyWith(color: primary),
  );
}
