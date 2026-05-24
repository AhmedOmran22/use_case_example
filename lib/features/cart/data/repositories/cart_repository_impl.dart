// lib/features/cart/data/repositories/cart_repository_impl.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/coupon_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _dataSource;

  CartRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<ProductEntity>>> getAvailableProducts() async {
    try {
      final products = await _dataSource.getAvailableProducts();
      return Right(products);
    } on Exception {
      return const Left(CartFailure('Failed to load products.'));
    }
  }

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems() async {
    try {
      final items = await _dataSource.getCartItems();
      return Right(items);
    } on Exception {
      return const Left(CartFailure('Failed to load cart.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> addItem({
    required String productId,
    required int quantity,
  }) async {
    try {
      await _dataSource.addItem(productId: productId, quantity: quantity);
      return const Right(unit);
    } on ProductNotFoundException {
      return const Left(ProductNotFoundFailure());
    } on Exception {
      return const Left(CartFailure('Failed to add item to cart.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeItem(String productId) async {
    try {
      await _dataSource.removeItem(productId);
      return const Right(unit);
    } on ItemNotInCartException {
      return const Left(ItemNotInCartFailure());
    } on Exception {
      return const Left(CartFailure('Failed to remove item from cart.'));
    }
  }

  @override
  Future<Either<Failure, CouponEntity>> validateCoupon(String code) async {
    try {
      final coupon = await _dataSource.validateCoupon(code);
      return Right(coupon);
    } on InvalidCouponException {
      return const Left(InvalidCouponFailure());
    } on Exception {
      return const Left(CouponFailure('Failed to validate coupon.'));
    }
  }
}
