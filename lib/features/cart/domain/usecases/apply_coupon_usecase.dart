// lib/features/cart/domain/usecases/apply_coupon_usecase.dart

import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/coupon_entity.dart';
import '../repositories/cart_repository.dart';

class ApplyCouponUseCase extends UseCase<CouponEntity, ApplyCouponParams> {
  final CartRepository _repository;

  ApplyCouponUseCase(this._repository);

  @override
  Future<Result<CouponEntity>> call(ApplyCouponParams params) async {
    // 1. Validate coupon code format via Validations utility.
    final codeResult = Validations.validateCouponCode(params.code);
    if (codeResult case Err(:final failure)) return Err(failure);
    final validCode = (codeResult as Ok<String>).value;

    // 2. Business rule: cart must exceed the minimum threshold.
    final totalResult =
        Validations.validateCartTotalForCoupon(params.cartSubtotal);
    if (totalResult case Err(:final failure)) return Err(failure);

    // 3. Prevent double-application of a coupon.
    if (params.alreadyHasCoupon) {
      return const Err(CouponAlreadyAppliedFailure());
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
