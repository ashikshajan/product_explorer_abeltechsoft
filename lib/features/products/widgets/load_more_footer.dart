import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';

class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    super.key,
    required this.isLoading,
    required this.hasFailed,
    required this.onRetry,
  });

  final bool isLoading;
  final bool hasFailed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && !hasFailed) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      child: Center(
        child: hasFailed
            ? Column(
                children: [
                  Text(
                    AppStrings.loadMoreFailed,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  TextButton(
                    onPressed: onRetry,
                    child: const Text(AppStrings.retry),
                  ),
                ],
              )
            : const CircularProgressIndicator(
                semanticsLabel: AppStrings.loading,
              ),
      ),
    );
  }
}
