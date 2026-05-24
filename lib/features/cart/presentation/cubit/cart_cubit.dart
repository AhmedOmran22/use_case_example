// lib/features/cart/presentation/cubit/cart_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/add_item_usecase.dart';
import '../../domain/usecases/apply_coupon_usecase.dart';
import '../../domain/usecases/calculate_final_price_usecase.dart';
import '../../domain/usecases/get_available_products_usecase.dart';
import '../../domain/usecases/get_cart_items_usecase.dart';
import '../../domain/usecases/remove_item_usecase.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final GetAvailableProductsUseCase _getAvailableProductsUseCase;
  final GetCartItemsUseCase _getCartItemsUseCase;
  final AddItemUseCase _addItemUseCase;
  final RemoveItemUseCase _removeItemUseCase;
  final ApplyCouponUseCase _applyCouponUseCase;
  final CalculateFinalPriceUseCase _calculateFinalPriceUseCase;

  CartCubit({
    required GetAvailableProductsUseCase getAvailableProductsUseCase,
    required GetCartItemsUseCase getCartItemsUseCase,
    required AddItemUseCase addItemUseCase,
    required RemoveItemUseCase removeItemUseCase,
    required ApplyCouponUseCase applyCouponUseCase,
    required CalculateFinalPriceUseCase calculateFinalPriceUseCase,
  })  : _getAvailableProductsUseCase = getAvailableProductsUseCase,
        _getCartItemsUseCase = getCartItemsUseCase,
        _addItemUseCase = addItemUseCase,
        _removeItemUseCase = removeItemUseCase,
        _applyCouponUseCase = applyCouponUseCase,
        _calculateFinalPriceUseCase = calculateFinalPriceUseCase,
        super(const CartInitial());

  Future<void> loadCart() async {
    emit(const CartLoading());

    final productsResult =
        await _getAvailableProductsUseCase(const NoParams());
    final itemsResult = await _getCartItemsUseCase(const NoParams());

    switch ((productsResult, itemsResult)) {
      case (Ok(:final value) as Ok, Ok(value: final items)):
        emit(CartLoaded(availableProducts: value, items: items));
      case (Err(:final failure), _):
        emit(CartError(failure.message));
      case (_, Err(:final failure)):
        emit(CartError(failure.message));
    }
  }

  Future<void> addItem(String productId) async {
    final current = state;
    if (current is! CartLoaded) return;

    final result = await _addItemUseCase(AddItemParams(productId: productId));
    switch (result) {
      case Ok():
        _refreshItems(current);
      case Err(:final failure):
        emit(current.copyWith(couponError: failure.message));
    }
  }

  Future<void> removeItem(String productId) async {
    final current = state;
    if (current is! CartLoaded) return;

    final result = await _removeItemUseCase(RemoveItemParams(productId));
    switch (result) {
      case Ok():
        _refreshItems(current, revalidateCoupon: true);
      case Err(:final failure):
        emit(current.copyWith(couponError: failure.message));
    }
  }

  Future<void> applyCoupon(String code) async {
    final current = state;
    if (current is! CartLoaded) return;

    final subtotal = current.items.fold(0.0, (s, i) => s + i.subtotal);

    final result = await _applyCouponUseCase(
      ApplyCouponParams(
        code: code,
        cartSubtotal: subtotal,
        alreadyHasCoupon: current.hasCoupon,
      ),
    );

    switch (result) {
      case Ok(value: final coupon):
        final breakdown = _calculateFinalPriceUseCase(
          CalculatePriceParams(items: current.items, coupon: coupon),
        );
        switch (breakdown) {
          case Ok(value: final price):
            emit(current.copyWith(
              appliedCoupon: coupon,
              priceBreakdown: price,
              clearCouponError: true,
            ));
          case Err(:final failure):
            emit(current.copyWith(couponError: failure.message));
        }
      case Err(:final failure):
        emit(current.copyWith(couponError: failure.message));
    }
  }

  void removeCoupon() {
    final current = state;
    if (current is! CartLoaded) return;

    final breakdown = _calculateFinalPriceUseCase(
      CalculatePriceParams(items: current.items),
    );

    switch (breakdown) {
      case Ok(:final value):
        emit(current.copyWith(
          clearCoupon: true,
          priceBreakdown: value,
          clearCouponError: true,
        ));
      case Err():
        emit(current.copyWith(clearCoupon: true, clearPriceBreakdown: true));
    }
  }

  // ─── Private helpers ────────────────────────────────────────────────────────

  Future<void> _refreshItems(
    CartLoaded current, {
    bool revalidateCoupon = false,
  }) async {
    final result = await _getCartItemsUseCase(const NoParams());
    switch (result) {
      case Ok(:final value):
        final newSubtotal = value.fold(0.0, (s, i) => s + i.subtotal);
        final couponStillValid =
            !revalidateCoupon || (current.hasCoupon && newSubtotal >= 500.0);

        final appliedCoupon = couponStillValid ? current.appliedCoupon : null;

        final breakdown = value.isNotEmpty
            ? _calculateFinalPriceUseCase(
                CalculatePriceParams(items: value, coupon: appliedCoupon),
              )
            : null;

        emit(current.copyWith(
          items: value,
          appliedCoupon: appliedCoupon,
          clearCoupon: !couponStillValid,
          priceBreakdown: breakdown is Ok ? (breakdown as Ok).value : null,
          clearPriceBreakdown: breakdown == null || breakdown is Err,
          clearCouponError: true,
        ));
      case Err(:final failure):
        emit(CartError(failure.message));
    }
  }
}
