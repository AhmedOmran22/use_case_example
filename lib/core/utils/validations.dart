// lib/core/utils/validations.dart

import '../errors/failures.dart';
import '../result/result.dart';

class Validations {
  Validations._();

  static const int _minPasswordLength = 8;
  static const int _minNameLength = 2;
  static const int _couponMinLength = 4;
  static const int _couponMaxLength = 20;
  static const double minimumCartTotalForCoupon = 500.0;

  static final _emailRegex =
      RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
  static final _nameRegex = RegExp(r"^[a-zA-Z\s'\-]+$");
  static final _couponRegex = RegExp(r'^[A-Z0-9]+$');
  static final _passwordUppercase = RegExp(r'[A-Z]');
  static final _passwordDigit = RegExp(r'[0-9]');

  static Result<String> validateEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure('Email cannot be empty.'));
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return const Err(ValidationFailure('Please enter a valid email address.'));
    }
    return Ok(trimmed);
  }

  static Result<String> validatePassword(String password) {
    if (password.isEmpty) {
      return const Err(ValidationFailure('Password cannot be empty.'));
    }
    if (password.length < _minPasswordLength) {
      return Err(ValidationFailure(
        'Password must be at least $_minPasswordLength characters.',
      ));
    }
    if (!_passwordUppercase.hasMatch(password)) {
      return const Err(
        ValidationFailure('Password must contain at least one uppercase letter.'),
      );
    }
    if (!_passwordDigit.hasMatch(password)) {
      return const Err(
        ValidationFailure('Password must contain at least one digit.'),
      );
    }
    return Ok(password);
  }

  static Result<String> validateName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure('Name cannot be empty.'));
    }
    if (trimmed.length < _minNameLength) {
      return Err(ValidationFailure(
        'Name must be at least $_minNameLength characters.',
      ));
    }
    if (!_nameRegex.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure(
          "Name can only contain letters, spaces, hyphens, and apostrophes.",
        ),
      );
    }
    return Ok(trimmed);
  }

  static Result<String> validateCouponCode(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.isEmpty) {
      return const Err(ValidationFailure('Coupon code cannot be empty.'));
    }
    if (trimmed.length < _couponMinLength) {
      return Err(ValidationFailure(
        'Coupon code must be at least $_couponMinLength characters.',
      ));
    }
    if (trimmed.length > _couponMaxLength) {
      return Err(ValidationFailure(
        'Coupon code must not exceed $_couponMaxLength characters.',
      ));
    }
    if (!_couponRegex.hasMatch(trimmed)) {
      return const Err(
        ValidationFailure('Coupon code may only contain letters and numbers.'),
      );
    }
    return Ok(trimmed);
  }

  /// Business rule: coupons are only eligible when the cart subtotal
  /// reaches [minimumCartTotalForCoupon].
  static Result<double> validateCartTotalForCoupon(double subtotal) {
    if (subtotal < minimumCartTotalForCoupon) {
      return Err(CartBelowMinimumFailure(subtotal, minimumCartTotalForCoupon));
    }
    return Ok(subtotal);
  }
}
