// lib/features/cart/domain/repositories/cart_repository.dart

import '../../../../core/result/result.dart';
import '../entities/cart_item_entity.dart';
import '../entities/coupon_entity.dart';
import '../entities/product_entity.dart';

abstract class CartRepository {
  Future<Result<List<ProductEntity>>> getAvailableProducts();

  Future<Result<List<CartItemEntity>>> getCartItems();

  Future<Result<void>> addItem({
    required String productId,
    required int quantity,
  });

  Future<Result<void>> removeItem(String productId);

  Future<Result<CouponEntity>> validateCoupon(String code);
}
