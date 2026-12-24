import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';
import '../network/api_exception.dart';

class SavedDataBanner extends StatelessWidget {
  const SavedDataBanner({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final ApiException failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final isOffline = failure.type == ApiErrorType.noConnection;
    return Material(
      color: context.colors.offlineBackground,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceLg,
          vertical: AppDimensions.spaceXs,
        ),
        child: Row(
          children: [
            Icon(
              isOffline ? Icons.cloud_off_outlined : Icons.sync_problem,
              size: 20,
              color: context.colors.offlineForeground,
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Expanded(
              child: Text(
                isOffline ? AppStrings.offlineBanner : AppStrings.staleBanner,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: context.colors.offlineForeground),
              ),
            ),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: context.colors.offlineForeground,
              ),
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
