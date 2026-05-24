// lib/features/cart/domain/repositories/cart_repository.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart_item_entity.dart';
import '../entities/coupon_entity.dart';
import '../entities/product_entity.dart';

abstract class CartRepository {
  Future<Either<Failure, List<ProductEntity>>> getAvailableProducts();

  Future<Either<Failure, List<CartItemEntity>>> getCartItems();

  Future<Either<Failure, Unit>> addItem({
    required String productId,
    required int quantity,
  });

  Future<Either<Failure, Unit>> removeItem(String productId);

  Future<Either<Failure, CouponEntity>> validateCoupon(String code);
}
