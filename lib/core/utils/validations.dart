// lib/core/utils/validations.dart

import 'package:fpdart/fpdart.dart';
import '../errors/failures.dart';

class Validations {
  Validations._();

  static const int _minPasswordLength = 8;
  static const int _minNameLength = 2;
  static const int _couponMinLength = 4;
  static const int _couponMaxLength = 20;
  static const double minimumCartTotalForCoupon = 500.0;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final _nameRegex = RegExp(r"^[a-zA-Z\s'\-]+$");
  static final _couponRegex = RegExp(r'^[A-Z0-9]+$');
  static final _passwordUppercase = RegExp(r'[A-Z]');
  static final _passwordDigit = RegExp(r'[0-9]');

  static Either<ValidationFailure, String> validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('Email cannot be empty.'));
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return const Left(ValidationFailure('Please enter a valid email address.'));
    }
    return Right(trimmed);
  }

  static Either<ValidationFailure, String> validatePassword(String password) {
    if (password.isEmpty) {
      return const Left(ValidationFailure('Password cannot be empty.'));
    }
    if (password.length < _minPasswordLength) {
      return Left(
        ValidationFailure(
          'Password must be at least $_minPasswordLength characters.',
        ),
      );
    }
    if (!_passwordUppercase.hasMatch(password)) {
      return const Left(
        ValidationFailure('Password must contain at least one uppercase letter.'),
      );
    }
    if (!_passwordDigit.hasMatch(password)) {
      return const Left(
        ValidationFailure('Password must contain at least one digit.'),
      );
    }
    return Right(password);
  }

  static Either<ValidationFailure, String> validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('Name cannot be empty.'));
    }
    if (trimmed.length < _minNameLength) {
      return Left(
        ValidationFailure('Name must be at least $_minNameLength characters.'),
      );
    }
    if (!_nameRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure(
          "Name can only contain letters, spaces, hyphens, and apostrophes.",
        ),
      );
    }
    return Right(trimmed);
  }

  static Either<ValidationFailure, String> validateCouponCode(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('Coupon code cannot be empty.'));
    }
    if (trimmed.length < _couponMinLength) {
      return Left(
        ValidationFailure(
          'Coupon code must be at least $_couponMinLength characters.',
        ),
      );
    }
    if (trimmed.length > _couponMaxLength) {
      return Left(
        ValidationFailure(
          'Coupon code must not exceed $_couponMaxLength characters.',
        ),
      );
    }
    if (!_couponRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure('Coupon code may only contain letters and numbers.'),
      );
    }
    return Right(trimmed);
  }

  /// Business rule: coupons are only eligible when the cart subtotal
  /// reaches [minimumCartTotalForCoupon].
  static Either<CartBelowMinimumFailure, double> validateCartTotalForCoupon(
    double subtotal,
  ) {
    if (subtotal < minimumCartTotalForCoupon) {
      return Left(CartBelowMinimumFailure(subtotal, minimumCartTotalForCoupon));
    }
    return Right(subtotal);
  }
}
