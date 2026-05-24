// lib/features/cart/domain/usecases/apply_coupon_usecase.dart

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/coupon_entity.dart';
import '../repositories/cart_repository.dart';

class ApplyCouponUseCase extends UseCase<CouponEntity, ApplyCouponParams> {
  final CartRepository _repository;

  ApplyCouponUseCase(this._repository);

  @override
  Future<Either<Failure, CouponEntity>> call(ApplyCouponParams params) async {
    // 1. Validate coupon code format via Validations utility.
    final codeResult = Validations.validateCouponCode(params.code);
    if (codeResult.isLeft()) {
      return Left(codeResult.fold((f) => f, (_) => const ValidationFailure('')));
    }
    final validCode = codeResult.fold((_) => '', (c) => c);

    // 2. Business rule: cart must exceed the minimum threshold.
    final totalResult =
        Validations.validateCartTotalForCoupon(params.cartSubtotal);
    if (totalResult.isLeft()) {
      return Left(
        totalResult.fold((f) => f, (_) => const ValidationFailure('')),
      );
    }

    // 3. Prevent double-application of a coupon.
    if (params.alreadyHasCoupon) {
      return const Left(CouponAlreadyAppliedFailure());
    }

    // 4. Delegate coupon lookup and validation to the repository.
    return _repository.validateCoupon(validCode);
  }
}

class ApplyCouponParams extends Equatable {
  final String code;
  final double cartSubtotal;
  final bool alreadyHasCoupon;

  const ApplyCouponParams({
    required this.code,
    required this.cartSubtotal,
    this.alreadyHasCoupon = false,
  });

  @override
  List<Object?> get props => [code, cartSubtotal, alreadyHasCoupon];
}
