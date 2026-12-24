import 'package:material_ui/material_ui.dart';

abstract final class AppTextStyles {
  /// null = platform default font
  static const String? fontFamily = null;

  static const FontWeight regular = FontWeight.w400;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  static const TextStyle headline = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 24,
    height: 1.25,
    fontWeight: bold,
  );

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 18,
    height: 1.3,
    fontWeight: semiBold,
  );

  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 15,
    height: 1.3,
    fontWeight: semiBold,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 15,
    height: 1.5,
    fontWeight: regular,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 14,
    height: 1.4,
    fontWeight: regular,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 12,
    height: 1.3,
    fontWeight: regular,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    letterSpacing: 0,
    fontSize: 13,
    height: 1.3,
    fontWeight: semiBold,
  );
}
