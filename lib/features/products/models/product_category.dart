import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';

part 'product_category.g.dart';

@JsonSerializable()
class ProductCategory {
  const ProductCategory({required this.slug, required this.name});

  factory ProductCategory.fromJson(JsonMap json) =>
      _$ProductCategoryFromJson(json);

  final String slug;
  final String name;

  JsonMap toJson() => _$ProductCategoryToJson(this);
}
