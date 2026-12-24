import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.splashBackground,
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 400),
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  size: AppDimensions.logoSize,
                  color: AppColors.onSplash,
                ),
                const SizedBox(height: AppDimensions.spaceLg),
                Text(
                  AppStrings.appName,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.onSplash,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  AppStrings.tagline,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSplash,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
