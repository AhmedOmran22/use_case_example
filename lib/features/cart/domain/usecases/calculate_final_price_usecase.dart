// lib/features/cart/domain/usecases/calculate_final_price_usecase.dart

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cart_item_entity.dart';
import '../entities/coupon_entity.dart';
import '../entities/price_breakdown_entity.dart';

/// Pure business logic — no repository needed.
/// Computes the full price breakdown from a list of items and an optional coupon.
class CalculateFinalPriceUseCase {
  Either<Failure, PriceBreakdownEntity> call(CalculatePriceParams params) {
    if (params.items.isEmpty) {
      return const Left(CartFailure('Cannot calculate price for an empty cart.'));
    }

    final subtotal = params.items.fold(
      0.0,
      (sum, item) => sum + item.subtotal,
    );

    if (params.coupon == null) {
      return Right(
        PriceBreakdownEntity(
          subtotal: subtotal,
          discountAmount: 0,
          discountPercentage: 0,
          finalPrice: subtotal,
        ),
      );
    }

    final discountAmount = subtotal * (params.coupon!.discountPercentage / 100);
    final finalPrice = subtotal - discountAmount;

    return Right(
      PriceBreakdownEntity(
        subtotal: subtotal,
        discountAmount: discountAmount,
        discountPercentage: params.coupon!.discountPercentage,
        finalPrice: finalPrice,
      ),
    );
  }
}

class CalculatePriceParams extends Equatable {
  final List<CartItemEntity> items;
  final CouponEntity? coupon;

  const CalculatePriceParams({required this.items, this.coupon});

  @override
  List<Object?> get props => [items, coupon];
}
