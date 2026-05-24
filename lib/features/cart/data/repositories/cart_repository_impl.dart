// lib/features/cart/data/repositories/cart_repository_impl.dart

import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/coupon_entity.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_local_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource _dataSource;

  CartRepositoryImpl(this._dataSource);

  @override
  Future<Result<List<ProductEntity>>> getAvailableProducts() async {
    try {
      final products = await _dataSource.getAvailableProducts();
      return Ok(products);
    } on Exception {
      return const Err(CartFailure('Failed to load products.'));
    }
  }

  @override
  Future<Result<List<CartItemEntity>>> getCartItems() async {
    try {
      final items = await _dataSource.getCartItems();
      return Ok(items);
    } on Exception {
      return const Err(CartFailure('Failed to load cart.'));
    }
  }

  @override
  Future<Result<void>> addItem({
    required String productId,
    required int quantity,
  }) async {
    try {
      await _dataSource.addItem(productId: productId, quantity: quantity);
      return const Ok(null);
    } on ProductNotFoundException {
      return const Err(ProductNotFoundFailure());
    } on Exception {
      return const Err(CartFailure('Failed to add item to cart.'));
    }
  }

  @override
  Future<Result<void>> removeItem(String productId) async {
    try {
      await _dataSource.removeItem(productId);
      return const Ok(null);
    } on ItemNotInCartException {
      return const Err(ItemNotInCartFailure());
    } on Exception {
      return const Err(CartFailure('Failed to remove item from cart.'));
    }
  }

  @override
  Future<Result<CouponEntity>> validateCoupon(String code) async {
    try {
      final coupon = await _dataSource.validateCoupon(code);
      return Ok(coupon);
    } on InvalidCouponException {
      return const Err(InvalidCouponFailure());
    } on Exception {
      return const Err(CouponFailure('Failed to validate coupon.'));
    }
  }
}
