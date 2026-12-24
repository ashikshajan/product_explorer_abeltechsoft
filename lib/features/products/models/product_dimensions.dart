import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';

part 'product_dimensions.g.dart';

/// The API doesn't mention a unit.
@JsonSerializable()
class ProductDimensions {
  const ProductDimensions({this.width = 0, this.height = 0, this.depth = 0});

  factory ProductDimensions.fromJson(JsonMap json) =>
      _$ProductDimensionsFromJson(json);

  final num width;
  final num height;
  final num depth;

  JsonMap toJson() => _$ProductDimensionsToJson(this);
}
