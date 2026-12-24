import 'package:json_annotation/json_annotation.dart';

import '../../../core/network/api_client.dart';
import '../../products/models/product.dart';

part 'cart_item.g.dart';

@JsonSerializable()
class CartItem {
  const CartItem({required this.product, required this.quantity});

  factory CartItem.fromJson(JsonMap json) => _$CartItemFromJson(json);

  final Product product;
  final int quantity;

  bool get canAddMore => quantity < product.stock;

  /// Only a hint, some products have a minimum above their stock.
  bool get isBelowMinimumOrder =>
      quantity < (product.minimumOrderQuantity ?? 0);

  double get total => product.discountedPrice * quantity;
  double get totalBeforeDiscount => product.price * quantity;

  JsonMap toJson() => _$CartItemToJson(this);
}
