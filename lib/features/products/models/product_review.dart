import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';

part 'product_review.g.dart';

/// Reviewer email is skipped on purpose.
@JsonSerializable()
class ProductReview {
  const ProductReview({
    this.rating = 0,
    this.comment = '',
    this.reviewerName = '',
    this.date,
  });

  factory ProductReview.fromJson(JsonMap json) => _$ProductReviewFromJson(json);

  final double rating;
  final String comment;
  final String reviewerName;
  @JsonKey(fromJson: _parseDate)
  final DateTime? date;

  static DateTime? _parseDate(String? value) => DateTime.tryParse(value ?? '');

  JsonMap toJson() => _$ProductReviewToJson(this);
}
