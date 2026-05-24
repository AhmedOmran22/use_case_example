// lib/features/cart/domain/entities/coupon_entity.dart

import 'package:equatable/equatable.dart';

class CouponEntity extends Equatable {
  final String code;
  final double discountPercentage;
  final String description;

  const CouponEntity({
    required this.code,
    required this.discountPercentage,
    required this.description,
  });

  @override
  List<Object?> get props => [code, discountPercentage];
}
