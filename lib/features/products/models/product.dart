import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';
import 'product_dimensions.dart';
import 'product_review.dart';

part 'product.g.dart';

enum StockLevel { inStock, low, out }

@JsonSerializable()
class Product {
  const Product({
    required this.id,
    required this.title,
    this.description = '',
    this.category = '',
    this.price = 0,
    this.discountPercentage = 0,
    this.rating = 0,
    this.stock = 0,
    this.tags = const [],
    this.brand,
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    this.reviews = const [],
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.images = const [],
    this.thumbnail = '',
  });

  factory Product.fromJson(JsonMap json) => _$ProductFromJson(json);

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final List<String> tags;
  final String? brand;
  final String? sku;
  final num? weight;
  final ProductDimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final List<ProductReview> reviews;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final List<String> images;
  final String thumbnail;
  int get discountPercent => discountPercentage.round();
  bool get hasDiscount => discountPercent > 0;

  /// Rounded so that quantity x price matches the cart total.
  double get discountedPrice =>
      hasDiscount ? (price * (100 - discountPercentage)).round() / 100 : price;

  List<String> get galleryImages =>
      images.isEmpty && thumbnail.isNotEmpty ? [thumbnail] : images;

  StockLevel get stockLevel {
    if (stock <= 0) return StockLevel.out;
    return availabilityStatus?.toLowerCase() == 'low stock'
        ? StockLevel.low
        : StockLevel.inStock;
  }

  JsonMap toJson() => _$ProductToJson(this);
}
