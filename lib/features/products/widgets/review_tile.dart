import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../models/product_review.dart';
import 'rating_label.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final ProductReview review;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final date = review.date;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    review.reviewerName.isEmpty
                        ? AppStrings.anonymousReviewer
                        : review.reviewerName,
                    style: textTheme.labelLarge,
                  ),
                ),
                RatingLabel(rating: review.rating),
              ],
            ),
            if (date != null)
              Text(Formatters.date(date), style: textTheme.bodySmall),
            const SizedBox(height: AppDimensions.spaceSm),
            Text(review.comment, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
