// lib/features/cart/data/models/coupon_model.dart

import '../../domain/entities/coupon_entity.dart';

class CouponModel extends CouponEntity {
  const CouponModel({
    required super.code,
    required super.discountPercentage,
    required super.description,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      code: json['code'] as String,
      discountPercentage: (json['discountPercentage'] as num).toDouble(),
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'discountPercentage': discountPercentage,
        'description': description,
      };
}
