// lib/features/cart/data/models/cart_item_model.dart

import '../../domain/entities/cart_item_entity.dart';
import 'product_model.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required ProductModel product,
    required super.quantity,
  }) : super(product: product);

  @override
  ProductModel get product => super.product as ProductModel;
}
