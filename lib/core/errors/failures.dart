// lib/core/errors/failures.dart

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

// ─── Validation ───────────────────────────────────────────────────────────────

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

// ─── Auth ─────────────────────────────────────────────────────────────────────

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure()
    : super('Invalid email or password. Please try again.');
}

class EmailAlreadyExistsFailure extends AuthFailure {
  const EmailAlreadyExistsFailure()
    : super('An account with this email already exists.');
}

class NotAuthenticatedFailure extends AuthFailure {
  const NotAuthenticatedFailure()
    : super('No authenticated session found. Please log in.');
}

// ─── Cart ─────────────────────────────────────────────────────────────────────

class CartFailure extends Failure {
  const CartFailure(super.message);
}

class ProductNotFoundFailure extends CartFailure {
  const ProductNotFoundFailure() : super('Product does not exist in catalog.');
}

class ItemNotInCartFailure extends CartFailure {
  const ItemNotInCartFailure() : super('This item is not in your cart.');
}

// ─── Coupon ───────────────────────────────────────────────────────────────────

class CouponFailure extends Failure {
  const CouponFailure(super.message);
}

class InvalidCouponFailure extends CouponFailure {
  const InvalidCouponFailure() : super('Coupon code is invalid or has expired.');
}

class CouponAlreadyAppliedFailure extends CouponFailure {
  const CouponAlreadyAppliedFailure()
    : super('A coupon has already been applied to your cart.');
}

class CartBelowMinimumFailure extends CouponFailure {
  CartBelowMinimumFailure(double current, double minimum)
    : super(
        'Your cart total (\$${current.toStringAsFixed(2)}) must reach '
        '\$${minimum.toStringAsFixed(0)} before applying a coupon.',
      );
}
