import 'package:material_ui/material_ui.dart';

/// Use with context.colors
class AppColors extends ThemeExtension<AppColors> {
  const AppColors._({
    required this.primary,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.skeleton,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.rating,
    required this.discount,
    required this.success,
    required this.warning,
    required this.error,
    required this.offlineBackground,
    required this.offlineForeground,
  });

  static const AppColors light = AppColors._(
    primary: Color(0xFF0F5C5C),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFF5F6F4),
    surface: Color(0xFFFFFFFF),
    skeleton: Color(0xFFDFE3DE),
    border: Color(0xFFDEE2DD),
    textPrimary: Color(0xFF17211F),
    textSecondary: Color(0xFF5A6663),
    rating: Color(0xFFE09A1A),
    discount: Color(0xFFB3372B),
    success: Color(0xFF23703F),
    warning: Color(0xFF8F5600),
    error: Color(0xFFB3261E),
    offlineBackground: Color(0xFFFFF1D6),
    offlineForeground: Color(0xFF6B4300),
  );

  static const AppColors dark = AppColors._(
    primary: Color(0xFF6CC5BF),
    onPrimary: Color(0xFF06302F),
    background: Color(0xFF101514),
    surface: Color(0xFF1A211F),
    skeleton: Color(0xFF2C3532),
    border: Color(0xFF2E3836),
    textPrimary: Color(0xFFE6ECEA),
    textSecondary: Color(0xFFA3B0AC),
    rating: Color(0xFFF0B445),
    discount: Color(0xFFFF9A8D),
    success: Color(0xFF7CCB95),
    warning: Color(0xFFF0B45C),
    error: Color(0xFFFFB4AB),
    offlineBackground: Color(0xFF3D2F12),
    offlineForeground: Color(0xFFFFDDA3),
  );

  /// Same colour as the native launch screens.
  static const Color splashBackground = Color(0xFF0F5C5C);
  static const Color onSplash = Color(0xFFFFFFFF);

  /// Light in both themes, dark products are hard to see otherwise.
  static const Color imageBackground = Color(0xFFEDEFEC);
  static const Color onImageBackground = Color(0xFF5A6663);

  final Color primary;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color skeleton;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color rating;
  final Color discount;
  final Color success;
  final Color warning;
  final Color error;
  final Color offlineBackground;
  final Color offlineForeground;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : other ?? this;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
