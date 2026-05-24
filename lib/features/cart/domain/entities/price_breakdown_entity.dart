// lib/features/cart/domain/entities/price_breakdown_entity.dart

import 'package:equatable/equatable.dart';

class PriceBreakdownEntity extends Equatable {
  final double subtotal;
  final double discountAmount;
  final double discountPercentage;
  final double finalPrice;

  const PriceBreakdownEntity({
    required this.subtotal,
    required this.discountAmount,
    required this.discountPercentage,
    required this.finalPrice,
  });

  bool get hasDiscount => discountAmount > 0;

  @override
  List<Object?> get props => [
        subtotal,
        discountAmount,
        discountPercentage,
        finalPrice,
      ];
}
