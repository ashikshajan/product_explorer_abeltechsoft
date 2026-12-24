import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';
import 'product.dart';

part 'products_page.g.dart';

@JsonSerializable(createToJson: false)
class ProductsPage {
  const ProductsPage({
    required this.products,
    required this.total,
    required this.skip,
  });

  factory ProductsPage.fromJson(JsonMap json) => _$ProductsPageFromJson(json);

  final List<Product> products;
  final int total;
  final int skip;
}
