// lib/features/cart/presentation/cubit/cart_state.dart

import 'package:equatable/equatable.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/coupon_entity.dart';
import '../../domain/entities/price_breakdown_entity.dart';
import '../../domain/entities/product_entity.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  final List<ProductEntity> availableProducts;
  final List<CartItemEntity> items;
  final CouponEntity? appliedCoupon;
  final PriceBreakdownEntity? priceBreakdown;

  /// Non-null when a coupon operation fails without wiping the rest of the UI.
  final String? couponError;

  const CartLoaded({
    required this.availableProducts,
    required this.items,
    this.appliedCoupon,
    this.priceBreakdown,
    this.couponError,
  });

  bool get isEmpty => items.isEmpty;
  bool get hasCoupon => appliedCoupon != null;

  CartLoaded copyWith({
    List<ProductEntity>? availableProducts,
    List<CartItemEntity>? items,
    CouponEntity? appliedCoupon,
    bool clearCoupon = false,
    PriceBreakdownEntity? priceBreakdown,
    bool clearPriceBreakdown = false,
    String? couponError,
    bool clearCouponError = false,
  }) {
    return CartLoaded(
      availableProducts: availableProducts ?? this.availableProducts,
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      priceBreakdown: clearPriceBreakdown
          ? null
          : (priceBreakdown ?? this.priceBreakdown),
      couponError: clearCouponError ? null : (couponError ?? this.couponError),
    );
  }

  @override
  List<Object?> get props => [
        availableProducts,
        items,
        appliedCoupon,
        priceBreakdown,
        couponError,
      ];
}

class CartError extends CartState {
  final String message;

  const CartError(this.message);

  @override
  List<Object?> get props => [message];
}
