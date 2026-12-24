import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';

class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.onAction,
    this.actionLabel = AppStrings.retry,
  });

  const MessageView.error({
    super.key,
    required this.message,
    required this.onAction,
    this.actionLabel = AppStrings.retry,
  }) : icon = Icons.error_outline,
       title = AppStrings.errorTitle;

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Center(
        // Scrolls when the text is large.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spaceXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: context.colors.textSecondary),
              const SizedBox(height: AppDimensions.spaceLg),
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                message,
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceXl),
              FilledButton(onPressed: onAction, child: Text(actionLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
